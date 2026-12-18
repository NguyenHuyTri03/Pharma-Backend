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

@Controller('import-slips')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class ImportSlipsController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get()
    getAllImportSlips() {
        return this.getAll('import_slips');
    }

    @Get(':id')
    getImportSlip(@Param('id', ParseIntPipe) id: number) {
        return this.getById('import_slips', id, 'Import slip');
    }

    @Post()
    @RequireFeaturePermission('import_slips', 'create')
    createImportSlip(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_IMPORT_SLIP', [
            body.employee_account_id,
            body.manager_account_id,
            body.supplier_id,
            body.contract_id,
            body.import_date,
            body.note,
            body.total_amount,
            req.user.positionCode === 'SE' ? 0 : body.status,
        ], req.user.id);
    }

    @Put(':id')
    @RequireFeaturePermission('import_slips', 'edit')
    updateImportSlip(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.updateDraftImportSlip(id, body, req);
    }

    private async updateDraftImportSlip(
        id: number,
        body: any,
        req: any,
    ) {
        await this.assertDraftRecord('import_slips', id, 'Import slip');
        return this.update(
            'import_slips',
            'UPDATE_IMPORT_SLIP',
            id,
            [
                body.employee_account_id,
                body.manager_account_id,
                body.supplier_id,
                body.contract_id,
                body.import_date,
                body.note,
                body.total_amount,
                req.user.positionCode === 'SE' ? 0 : body.status,
            ],
            req.user.id,
            'Import slip',
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('import_slips', 'delete')
    deleteImportSlip(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.deleteDraftImportSlip(id, req);
    }

    private async deleteDraftImportSlip(id: number, req: any) {
        await this.assertDraftRecord('import_slips', id, 'Import slip');
        return this.delete(
            'import_slips',
            'DELETE_IMPORT_SLIP',
            id,
            req.user.id,
            'Import slip',
        );
    }
}
