import { Body, Controller, Delete, Get, Param, ParseIntPipe, Post, Put, Req, UseGuards } from '@nestjs/common';
import { BaseTemplateController } from '../base-template/base-template.controller';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
    RequireFeaturePermission,
} from '../../auth/guard/position-access.guard';

@Controller('batches')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class BatchesController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get('count')
    @RequireFeaturePermission('batches', 'view')
    countAll() {
        return this.countRecords('batches');
    }

    @Get('expiry-details')
    @RequireFeaturePermission('batches', 'view')
    async checkExpiryDetails() {
        return await this.databaseService.query(
            `select b.*, datediff(expiry_date, curdate()) remaining_days, m.name med_name from batches b inner join medicines m on m.id = b.medicine_id where datediff(expiry_date, curdate()) <= 60`
        );
    }

    @Get('expiry-check')
    @RequireFeaturePermission('batches', 'view')
    checkExpiryCount() {
        return this.countByQuery(
            `select count(*) total from batches b inner join medicines m on m.id = b.medicine_id where datediff(expiry_date, curdate()) <= 60`,
        );
    }

    @Get()
    @RequireFeaturePermission('batches', 'view')
    getAllBatches() {
        return this.getAll('batches');
    }

    @Get(':id')
    getBatch(@Param('id', ParseIntPipe) id: number) {
        return this.getById('batches', id, 'Batch');
    }

    @Post()
    @RequireFeaturePermission('batches', 'create')
    createBatch(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_BATCH', [
            body.medicine_id,
            body.batch_number,
            body.manufacture_date,
            body.expiry_date,
            body.quantity,
            body.storage_location,
        ], req.user.id);
    }

    @Put(':id')
    @RequireFeaturePermission('batches', 'edit')
    updateBatch(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.update(
            'batches',
            'UPDATE_BATCH',
            id,
            [
                body.medicine_id,
                body.batch_number,
                body.manufacture_date,
                body.expiry_date,
                body.quantity,
                body.storage_location,
            ],
            req.user.id,
            'Batch',
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('batches', 'delete')
    deleteBatch(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.delete(
            'batches',
            'DELETE_BATCH',
            id,
            req.user.id,
            'Batch',
        );
    }
}