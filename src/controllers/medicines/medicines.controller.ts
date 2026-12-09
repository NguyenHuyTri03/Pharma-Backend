import {
    Controller, Get, Post, Put, Delete,
    Param, Body, ParseIntPipe, Req,
    UseGuards,
} from '@nestjs/common';
import { DatabaseService } from '../../database/database.service';
import { BaseTemplateController } from '../base-template/base-template.controller';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
} from '../../auth/guard/position-access.guard';

@Controller('medicines')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class MedicinesController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get('count')
    countAll() {
        return this.countRecords('medicines');
    }

    @Get()
    getAllMedicines() {
        return this.getAll('medicines');
    }

    @Get(':id')
    getMedicine(@Param('id', ParseIntPipe) id: number) {
        return this.getById('medicines', id, 'Medicine');
    }

    @Post()
    @RequirePositionCapability('manageAll')
    createMedicine(@Body() body: any, @Req() req: any) {

        return this.create('CREATE_MEDICINE', [
            body.name,
            body.active_ingredient,
            body.strength,
            body.unit,
            body.dosage_form,
            body.indication,
            body.contraindication,
            body.import_price,
            body.sale_price,
        ], req.user.sub);
    }

    @Put(':id')
    @RequirePositionCapability('manageAll')
    updateMedicine(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.update(
            'medicines',
            'UPDATE_MEDICINE',
            id,
            [
                body.name,
                body.active_ingredient,
                body.strength,
                body.unit,
                body.dosage_form,
                body.indication,
                body.contraindication,
                body.import_price,
                body.sale_price,
            ],
            req.user.sub,
            'Medicine',
        );
    }

    @Delete(':id')
    @RequirePositionCapability('manageAll')
    deleteMedicine(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.delete(
            'medicines',
            'DELETE_MEDICINE',
            id,
            req.user.sub,
            'Medicine',
        );
    }
}
