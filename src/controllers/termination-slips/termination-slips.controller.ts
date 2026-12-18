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

@Controller('termination-slips')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class TerminationSlipsController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get()
    getAllTerminationSlips() {
        return this.getAll('termination_slips');
    }

    @Get(':id')
    getTerminationSlip(@Param('id', ParseIntPipe) id: number) {
        return this.getById(
            'termination_slips',
            id,
            'Termination slip',
        );
    }

    @Post()
    @RequireFeaturePermission('termination_slips', 'create')
    createTerminationSlip(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_TERMINATION_SLIP', [
            body.employee_account_id,
            body.manager_account_id,
            body.department_id,
            body.termination_date,
            body.note,
            body.total_amount,
            req.user.positionCode === 'SE' ? 0 : body.status,
        ], req.user.id);
    }

    @Put(':id')
    @RequireFeaturePermission('termination_slips', 'edit')
    updateTerminationSlip(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.updateDraftTerminationSlip(id, body, req);
    }

    private async updateDraftTerminationSlip(
        id: number,
        body: any,
        req: any,
    ) {
        await this.assertDraftRecord(
            'termination_slips',
            id,
            'Termination slip',
        );
        return this.update(
            'termination_slips',
            'UPDATE_TERMINATION_SLIP',
            id,
            [
                body.employee_account_id,
                body.manager_account_id,
                body.department_id,
                body.termination_date,
                body.note,
                body.total_amount,
                req.user.positionCode === 'SE' ? 0 : body.status,
            ],
            req.user.id,
            'Termination slip',
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('termination_slips', 'delete')
    deleteTerminationSlip(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.deleteDraftTerminationSlip(id, req);
    }

    private async deleteDraftTerminationSlip(id: number, req: any) {
        await this.assertDraftRecord(
            'termination_slips',
            id,
            'Termination slip',
        );
        return this.delete(
            'termination_slips',
            'DELETE_TERMINATION_SLIP',
            id,
            req.user.id,
            'Termination slip',
        );
    }
}
