import {
    Controller,
    BadRequestException,
    Body,
    Delete,
    Get,
    Param,
    ParseIntPipe,
    NotFoundException,
    Post,
    Put,
    Req,
    UseGuards,
} from '@nestjs/common';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
    RequireFeaturePermission,
} from '../../auth/guard/position-access.guard';

@Controller('positions')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class PositionsController {
    constructor(private readonly databaseService: DatabaseService) { }

    @Get()
    @RequireFeaturePermission('role_permissions', 'view')
    getAllPositions() {
        return this.databaseService.query(
            'SELECT position_id AS id, position_id, position_code, full_position_name FROM `position` ORDER BY position_id',
        );
    }

    @Get('permissions')
    @RequireFeaturePermission('role_permissions', 'view')
    async getPermissionMatrix() {
        const roles = await this.databaseService.query(
            'SELECT position_id AS role_id, position_code, full_position_name FROM `position` ORDER BY position_id',
        );
        const permissions = await this.databaseService.query(
            'SELECT role_id, feature_key, action_key, allowed FROM role_permissions',
        );

        return { roles, permissions };
    }

    @Get(':id/permissions')
    @RequireFeaturePermission('role_permissions', 'view')
    async getRolePermissions(@Param('id', ParseIntPipe) id: number) {
        return this.databaseService.query(
            'SELECT feature_key, action_key, allowed FROM role_permissions WHERE role_id = ?',
            [id],
        );
    }

    @Put(':id/permissions')
    @RequireFeaturePermission('role_permissions', 'edit')
    async updateRolePermissions(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: { permissions?: Array<{ feature_key: string; action_key: string; allowed: boolean }> },
        @Req() req: any,
    ) {
        if (!Array.isArray(body.permissions)) {
            throw new BadRequestException('Permissions must be an array');
        }

        const roleRows = await this.databaseService.query(
            'SELECT position_code FROM `position` WHERE position_id = ?',
            [id],
        );
        if (!Array.isArray(roleRows) || roleRows.length === 0) {
            throw new NotFoundException('Role not found');
        }

        await this.databaseService.queryAsUser(
            'DELETE FROM role_permissions WHERE role_id = ?',
            [id],
            req.user.id,
        );

        for (const permission of body.permissions) {
            await this.databaseService.queryAsUser(
                'INSERT INTO role_permissions (role_id, feature_key, action_key, allowed) VALUES (?, ?, ?, ?)',
                [id, permission.feature_key, permission.action_key, permission.allowed ? 1 : 0],
                req.user.id,
            );
        }

        return { message: 'Role permissions updated' };
    }

    @Get(':id')
    async getPosition(@Param('id', ParseIntPipe) id: number) {
        const rows = await this.databaseService.query(
            'SELECT position_id AS id, position_id, position_code, full_position_name FROM `position` WHERE position_id = ?',
            [id],
        );

        if (!Array.isArray(rows) || rows.length === 0) {
            throw new NotFoundException('Position not found');
        }

        return rows[0];
    }

    @Post()
    @RequireFeaturePermission('role_permissions', 'create')
    async createPosition(
        @Body() body: { position_code: string; full_position_name: string },
        @Req() req: any,
    ) {
        if (!body.position_code?.trim() || !body.full_position_name?.trim()) {
            throw new BadRequestException('Role code and name are required');
        }

        const positionCode = body.position_code.trim().toUpperCase();
        if (positionCode.length > 10) {
            throw new BadRequestException('Role code must be 10 characters or fewer');
        }

        return this.databaseService.queryAsUser(
            'INSERT INTO `position` (position_code, full_position_name) VALUES (?, ?)',
            [positionCode, body.full_position_name.trim()],
            req.user.id,
        );
    }

    @Put(':id')
    @RequireFeaturePermission('role_permissions', 'edit')
    async updatePosition(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: { position_code?: string; full_position_name?: string },
        @Req() req: any,
    ) {
        const rows = await this.databaseService.query(
            'SELECT position_code FROM `position` WHERE position_id = ?',
            [id],
        );
        if (!Array.isArray(rows) || rows.length === 0) {
            throw new NotFoundException('Role not found');
        }
        if (['AD', 'MG'].includes((rows[0] as { position_code: string }).position_code)) {
            throw new BadRequestException('AD and MG roles cannot be renamed');
        }

        const assignments: string[] = [];
        const values: Array<string | number> = [];
        if (body.position_code !== undefined) {
            assignments.push('position_code = ?');
            values.push(body.position_code.trim().toUpperCase());
        }
        if (body.full_position_name !== undefined) {
            assignments.push('full_position_name = ?');
            values.push(body.full_position_name.trim());
        }
        if (assignments.length === 0) {
            throw new BadRequestException('No role fields were provided');
        }

        values.push(id);
        return this.databaseService.queryAsUser(
            `UPDATE \`position\` SET ${assignments.join(', ')} WHERE position_id = ?`,
            values,
            req.user.id,
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('role_permissions', 'delete')
    async deletePosition(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        const rows = await this.databaseService.query(
            'SELECT position_code FROM `position` WHERE position_id = ?',
            [id],
        );
        if (!Array.isArray(rows) || rows.length === 0) {
            throw new NotFoundException('Role not found');
        }
        if (['AD', 'MG'].includes((rows[0] as { position_code: string }).position_code)) {
            throw new BadRequestException('AD and MG roles cannot be deleted');
        }

        return this.databaseService.queryAsUser(
            'DELETE FROM `position` WHERE position_id = ?',
            [id],
            req.user.id,
        );
    }
}
