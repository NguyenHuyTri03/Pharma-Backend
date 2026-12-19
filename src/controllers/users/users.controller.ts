import {
    BadRequestException,
    Body,
    Controller,
    Delete,
    Get,
    ConflictException,
    NotFoundException,
    UnauthorizedException,
    Param,
    ParseIntPipe,
    Post,
    Query,
    Put,
    Req,
    UseGuards,
} from '@nestjs/common';
import { randomInt } from 'crypto';
import { DatabaseService } from './../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
    RequireFeaturePermission,
} from '../../auth/guard/position-access.guard';
import * as bcrypt from 'bcrypt';

interface UserCreateBody {
    employee_id: number;
    password: string;
    permission_id?: number | null;
}

interface UserUpdateBody {
    employee_id?: number;
    password?: string;
    permission_id?: number | null;
}

@Controller('users')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class UsersController {
    constructor(
        private readonly DatabaseService: DatabaseService,
    ) { }

    @Get('username-preview')
    async getUsernamePreview(
        @Query('employeeId', ParseIntPipe) employeeId: number,
    ) {
        const positionCode = await this.getEmployeePositionCode(employeeId);
        return { username: await this.generateAvailableUsername(positionCode) };
    }

    @Get('slip-options')
    @RequireFeaturePermission('import_slips', 'view')
    async getSlipOptions() {
        const result = await this.DatabaseService.query(
            'SELECT id, username FROM accounts ORDER BY id',
        );
        return result;
    }

    @Get('manager-slip-options')
    @RequireFeaturePermission('import_slips', 'view')
    async getManagerSlipOptions() {
        const result = await this.DatabaseService.query(
            `SELECT a.id, a.username
             FROM accounts a
             JOIN employees e ON e.id = a.employee_id
             JOIN position ep ON ep.position_id = e.position_id
             LEFT JOIN position pp ON pp.position_id = a.permission_id
             WHERE COALESCE(pp.position_id, ep.position_id) IN (
                 SELECT DISTINCT role_id
                 FROM role_permissions
                 WHERE feature_key = 'accounts'
                   AND action_key = 'view'
                   AND allowed = 1
             )
             AND COALESCE(pp.position_id, ep.position_id) IN (
                 SELECT DISTINCT role_id
                 FROM role_permissions
                 WHERE feature_key IN ('import_slips', 'export_slips', 'termination_slips')
                   AND action_key = 'approve_confirm'
                   AND allowed = 1
             )
             ORDER BY a.id`,
        );
        return result;
    }

    @Get(':id')
    @RequireFeaturePermission('accounts', 'view')
    async getUser(@Param('id', ParseIntPipe) id: number) {
        const result = await this.DatabaseService.query(
            'SELECT ID AS id, EMPLOYEE_ID AS employee_id, USERNAME AS username, PERMISSION_ID AS permission_id, LAST_LOGIN_TIME AS last_login_time FROM ACCOUNTS WHERE ID = ?',
            [id],
        )

        if ((result as any[]).length === 0) {
            throw new NotFoundException('User not found');
        }

        return (result as any[])[0];
    }

    @Get('')
    @RequireFeaturePermission('accounts', 'view')
    async getAllUsers() {
        const result = await this.DatabaseService.query(
            'SELECT ID AS id, EMPLOYEE_ID AS employee_id, USERNAME AS username, PERMISSION_ID AS permission_id, LAST_LOGIN_TIME AS last_login_time FROM ACCOUNTS'
        )

        return result;
    }

    @Post()
    @RequireFeaturePermission('accounts', 'create')
    async createUser(@Body() body: UserCreateBody, @Req() req: any) {
        if (body.permission_id !== undefined && body.permission_id !== null) {
            await this.validatePermissionRole(body.permission_id);
        }
        const positionCode = await this.getEmployeePositionCode(body.employee_id);
        const hashedPassword = await bcrypt.hash(body.password, 12);

        for (let attempt = 0; attempt < 5; attempt += 1) {
            const username = await this.generateAvailableUsername(positionCode);
            try {
                await this.DatabaseService.queryAsUser(
                    'INSERT INTO ACCOUNTS (EMPLOYEE_ID, USERNAME, PASSWORD, PERMISSION_ID) VALUES (?, ?, ?, ?)',
                    [
                        body.employee_id,
                        username,
                        hashedPassword,
                        body.permission_id ?? null,
                    ],
                    req.user.id,
                );

                return { username };
            } catch (error) {
                if (this.getDatabaseErrorCode(error) !== 'ER_DUP_ENTRY') {
                    throw error;
                }
            }
        }

        throw new ConflictException(
            'Could not generate a unique username; please try again',
        );
    }

    @Put(':id')
    @RequireFeaturePermission('accounts', 'edit')
    async updateUser(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: UserUpdateBody,
        @Req() req: any,
    ) {
        const existingUser = await this.DatabaseService.query(
            'SELECT ID FROM ACCOUNTS WHERE ID = ?',
            [id],
        );
        if ((existingUser as any[]).length === 0) {
            throw new NotFoundException('User not found');
        }
        if (body.permission_id !== undefined && body.permission_id !== null) {
            await this.validatePermissionRole(body.permission_id);
        }

        const assignments: string[] = [];
        const values: Array<number | string | null> = [];

        if (body.employee_id !== undefined) {
            assignments.push('EMPLOYEE_ID = ?');
            values.push(body.employee_id);
        }
        if (body.permission_id !== undefined) {
            assignments.push('PERMISSION_ID = ?');
            values.push(body.permission_id);
        }
        if (body.password) {
            assignments.push('PASSWORD = ?');
            values.push(await bcrypt.hash(body.password, 12));
        }

        if (assignments.length === 0) {
            throw new BadRequestException('No user fields were provided');
        }

        values.push(id);
        return this.DatabaseService.queryAsUser(
            `UPDATE ACCOUNTS SET ${assignments.join(', ')} WHERE ID = ?`,
            values,
            req.user.id,
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('accounts', 'delete')
    async deleteUser(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        const existingUser = await this.DatabaseService.query(
            'SELECT ID FROM ACCOUNTS WHERE ID = ?',
            [id],
        );
        if ((existingUser as any[]).length === 0) {
            throw new NotFoundException('User not found');
        }

        if (
            !Number.isSafeInteger(req.user?.id)
            || req.user.id <= 0
        ) {
            throw new UnauthorizedException(
                'Invalid or missing user ID',
            );
        }

        const actor = await this.DatabaseService.query(
            'SELECT ID FROM ACCOUNTS WHERE ID = ?',
            [req.user.id],
        );
        if ((actor as any[]).length === 0) {
            throw new UnauthorizedException(
                'Invalid or missing user ID',
            );
        }

        const result = await this.DatabaseService.queryAsUser(
            'DELETE FROM ACCOUNTS WHERE id = ?',
            [id],
            req.user.id,
        );

        return {
            message: 'User deleted',
            affectedRows: (result as any).affectedRows
        };
    }

    private async validatePermissionRole(permissionId: number): Promise<void> {
        const rows = await this.DatabaseService.query(
            'SELECT position_id FROM `position` WHERE position_id = ?',
            [permissionId],
        );
        if (!Array.isArray(rows) || rows.length === 0) {
            throw new BadRequestException('Invalid role');
        }
    }

    private async getEmployeePositionCode(employeeId: number): Promise<string> {
        const rows = await this.DatabaseService.query(
            'SELECT p.position_code FROM employees e JOIN `position` p ON p.position_id = e.position_id WHERE e.id = ?',
            [employeeId],
        );

        if (!Array.isArray(rows) || rows.length === 0) {
            throw new NotFoundException('Employee or position not found');
        }

        return (rows[0] as { position_code: string }).position_code;
    }

    private async generateAvailableUsername(positionCode: string): Promise<string> {
        for (let attempt = 0; attempt < 20; attempt += 1) {
            const letters = Array.from({ length: 3 }, () =>
                String.fromCharCode(randomInt(65, 91)),
            ).join('');
            const candidate = `${letters}${randomInt(1, 10)}${positionCode}`;
            const rows = await this.DatabaseService.query(
                'SELECT id FROM accounts WHERE username = ?',
                [candidate],
            );

            if (Array.isArray(rows) && rows.length === 0) return candidate;
        }

        throw new ConflictException(
            'Could not generate an available username; please try again',
        );
    }

    private getDatabaseErrorCode(error: unknown): string | undefined {
        if (
            typeof error === 'object'
            && error !== null
            && 'code' in error
            && typeof error.code === 'string'
        ) {
            return error.code;
        }

        return undefined;
    }
}
