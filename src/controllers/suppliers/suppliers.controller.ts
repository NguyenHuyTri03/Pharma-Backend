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

@Controller('suppliers')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class SuppliersController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get()
    getAllSuppliers() {
        return this.getAll('suppliers');
    }

    @Get(':id')
    getSupplier(@Param('id', ParseIntPipe) id: number) {
        return this.getById('suppliers', id, 'Supplier');
    }

    @Post()
    @RequireFeaturePermission('suppliers', 'create')
    createSupplier(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_SUPPLIER', [
            body.name,
            body.tax_code ?? null,
            body.phone ?? null,
        ], req.user.id);
    }

    @Put(':id')
    @RequireFeaturePermission('suppliers', 'edit')
    updateSupplier(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.update(
            'suppliers',
            'UPDATE_SUPPLIER',
            id,
            [
                body.name,
                body.tax_code ?? null,
                body.phone ?? null,
            ],
            req.user.id,
            'Supplier',
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('suppliers', 'delete')
    deleteSupplier(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.delete(
            'suppliers',
            'DELETE_SUPPLIER',
            id,
            req.user.id,
            'Supplier',
        );
    }
}
