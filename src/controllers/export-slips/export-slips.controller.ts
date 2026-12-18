import {
    Controller, Get, Post, Put, Delete,
    Param, Body, ParseIntPipe, Req, UseGuards,
} from '@nestjs/common';
import { BaseTemplateController } from '../base-template/base-template.controller';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
    RequireFeaturePermission,
} from '../../auth/guard/position-access.guard';

@Controller('export-slips')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class ExportSlipsController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get()
    getAllExportSlips() {
        return this.getAll('export_slips');
    }

    @Get(':id')
    getExportSlip(@Param('id', ParseIntPipe) id: number) {
        return this.getById('export_slips', id, 'Export slip');
    }

    @Post()
    @RequireFeaturePermission('export_slips', 'create')
    createExportSlip(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_EXPORT_SLIP', [
            body.employee_account_id,
            body.manager_account_id,
            body.department_id,
            body.export_date,
            body.note,
            body.total_amount,
            req.user.positionCode === 'SE' ? 0 : body.status,
        ], req.user.id);
    }

    @Put(':id')
    @RequireFeaturePermission('export_slips', 'edit')
    updateExportSlip(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.updateDraftExportSlip(id, body, req);
    }

    private async updateDraftExportSlip(
        id: number,
        body: any,
        req: any,
    ) {
        await this.assertDraftRecord('export_slips', id, 'Export slip');
        return this.update(
            'export_slips',
            'UPDATE_EXPORT_SLIP',
            id,
            [
                body.employee_account_id,
                body.manager_account_id,
                body.department_id,
                body.export_date,
                body.note,
                body.total_amount,
                req.user.positionCode === 'SE' ? 0 : body.status,
            ],
            req.user.id,
            'Export slip',
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('export_slips', 'delete')
    deleteExportSlip(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.deleteDraftExportSlip(id, req);
    }

    private async deleteDraftExportSlip(id: number, req: any) {
        await this.assertDraftRecord('export_slips', id, 'Export slip');
        return this.delete(
            'export_slips',
            'DELETE_EXPORT_SLIP',
            id,
            req.user.id,
            'Export slip',
        );
    }
}
