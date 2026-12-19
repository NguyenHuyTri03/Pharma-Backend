import {
    CanActivate,
    ExecutionContext,
    ForbiddenException,
    Injectable,
    SetMetadata,
    UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { DatabaseService } from '../../database/database.service';

export type PositionCapability = 'manageAll' | 'manageSlips';
export type PositionAction = 'view' | 'create' | 'edit' | 'delete' | 'approve_confirm';

const POSITION_CAPABILITY = 'position_capability';
const FEATURE_PERMISSION = 'feature_permission';

export const RequirePositionCapability = (
    capability: PositionCapability,
) => SetMetadata(POSITION_CAPABILITY, capability);

export const RequireFeaturePermission = (
    feature: string,
    action: PositionAction,
) => SetMetadata(FEATURE_PERMISSION, { feature, action });

@Injectable()
export class PositionAccessGuard implements CanActivate {
    constructor(
        private readonly reflector: Reflector,
        private readonly databaseService: DatabaseService,
    ) { }

    async canActivate(context: ExecutionContext): Promise<boolean> {
        const featurePermission = this.reflector.getAllAndOverride<{
            feature: string;
            action: PositionAction;
        }>(FEATURE_PERMISSION, [context.getHandler(), context.getClass()]);

        const capability = this.reflector.getAllAndOverride<PositionCapability>(
            POSITION_CAPABILITY,
            [context.getHandler(), context.getClass()],
        );

        const request = context.switchToHttp().getRequest();
        const accountId = request.user?.id;
        const rows = await this.databaseService.query(
            'SELECT COALESCE(pp.position_id, ep.position_id) AS role_id, COALESCE(pp.position_code, ep.position_code) AS position_code FROM accounts a JOIN employees e ON e.id = a.employee_id JOIN `position` ep ON ep.position_id = e.position_id LEFT JOIN `position` pp ON pp.position_id = a.permission_id WHERE a.id = ?',
            [accountId],
        );
        const positionCode = Array.isArray(rows)
            ? (rows[0] as { position_code?: string } | undefined)?.position_code
            : undefined;
        const roleId = Array.isArray(rows)
            ? (rows[0] as { role_id?: number } | undefined)?.role_id
            : undefined;

        if (!positionCode) {
            throw new UnauthorizedException(
                'The account has no assigned position',
            );
        }

        request.user.positionCode = positionCode;

        if (featurePermission && roleId) {
            if (featurePermission.action === 'view') {
                return true;
            }

            const action = featurePermission.action === 'edit'
                && request.body
                && Object.prototype.hasOwnProperty.call(request.body, 'status')
                && Number(request.body.status) !== 0
                ? 'approve_confirm'
                : featurePermission.action;
            const permissionRows = await this.databaseService.query(
                'SELECT allowed FROM role_permissions WHERE role_id = ? AND feature_key = ? AND action_key = ?',
                [roleId, featurePermission.feature, action],
            );
            if (
                Array.isArray(permissionRows)
                && permissionRows.length > 0
                && Number((permissionRows[0] as { allowed: number }).allowed) === 1
            ) {
                return true;
            }
            throw new ForbiddenException(
                'Người dùng không đủ quyền truy cập',
            );
        }

        if (!capability) return true;

        const isManagerOrAdmin = positionCode === 'AD' || positionCode === 'MG';
        const isSlipManager = capability === 'manageSlips'
            && positionCode === 'SE';
        const isContractManagerImportDetail = capability === 'manageSlips'
            && positionCode === 'CM'
            && request.body
            && (
                request.body.import_slip_id !== null
                && request.body.import_slip_id !== undefined
            );

        if (
            positionCode === 'SE'
            && capability === 'manageSlips'
            && request.body
            && Object.prototype.hasOwnProperty.call(request.body, 'status')
            && Number(request.body.status) !== 0
        ) {
            throw new ForbiddenException(
                'Storage employees cannot change slip status',
            );
        }

        if (!isManagerOrAdmin && !isSlipManager && !isContractManagerImportDetail) {
            throw new ForbiddenException(
                'Không đủ quyền quản lý',
            );
        }

        return true;
    }
}
