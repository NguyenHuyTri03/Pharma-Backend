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

const POSITION_CAPABILITY = 'position_capability';

export const RequirePositionCapability = (
    capability: PositionCapability,
) => SetMetadata(POSITION_CAPABILITY, capability);

@Injectable()
export class PositionAccessGuard implements CanActivate {
    constructor(
        private readonly reflector: Reflector,
        private readonly databaseService: DatabaseService,
    ) { }

    async canActivate(context: ExecutionContext): Promise<boolean> {
        const capability = this.reflector.getAllAndOverride<PositionCapability>(
            POSITION_CAPABILITY,
            [context.getHandler(), context.getClass()],
        );
        if (!capability) return true;

        const request = context.switchToHttp().getRequest();
        const accountId = request.user?.id;
        const rows = await this.databaseService.query(
            'SELECT p.position_code FROM accounts a JOIN employees e ON e.id = a.employee_id JOIN `position` p ON p.position_id = e.position_id WHERE a.id = ?',
            [accountId],
        );
        const positionCode = Array.isArray(rows)
            ? (rows[0] as { position_code?: string } | undefined)?.position_code
            : undefined;

        if (!positionCode) {
            throw new UnauthorizedException(
                'The account has no assigned position',
            );
        }

        request.user.positionCode = positionCode;

        const isManagerOrAdmin = positionCode === 'AD' || positionCode === 'MG';
        const isSlipManager = capability === 'manageSlips'
            && positionCode === 'SE';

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

        if (!isManagerOrAdmin && !isSlipManager) {
            throw new ForbiddenException(
                'Your position cannot manage this resource',
            );
        }

        return true;
    }
}
