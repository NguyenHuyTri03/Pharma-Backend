import { Body, Controller, Delete, Get, Param, ParseIntPipe, Post, Put, Req, UseGuards } from '@nestjs/common';
import { BaseTemplateController } from '../base-template/base-template.controller';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
    RequireFeaturePermission,
} from '../../auth/guard/position-access.guard';

@Controller('contracts')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class ContractsController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get()
    @RequireFeaturePermission('contracts', 'view')
    getAllContracts() {
        return this.getAll('contracts');
    }

    @Get(':id')
    getContract(@Param('id', ParseIntPipe) id: number) {
        return this.getById('contracts', id, 'Contract');
    }

    @Post()
    @RequireFeaturePermission('contracts', 'create')
    createContract(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_CONTRACT', [
            body.supplier_id,
            body.medicine_id,
            body.unit_price,
            body.effective_date,
            body.status,
            body.total_value,
        ], req.user.id);
    }

    @Put(':id')
    @RequireFeaturePermission('contracts', 'edit')
    updateContract(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.update(
            'contracts',
            'UPDATE_CONTRACT',
            id,
            [
                body.supplier_id,
                body.medicine_id,
                body.unit_price,
                body.effective_date,
                body.status,
                body.total_value,
            ],
            req.user.id,
            'Contract',
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('contracts', 'delete')
    deleteContract(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.delete(
            'contracts',
            'DELETE_CONTRACT',
            id,
            req.user.id,
            'Contract',
        );
    }
}
