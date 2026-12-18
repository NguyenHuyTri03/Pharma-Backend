import {
    Controller, Get, Post, Put, Delete,
    Param, Body, ParseIntPipe, Req, UseGuards,
} from '@nestjs/common';
import { DatabaseService } from '../../database/database.service';
import { BaseTemplateController } from '../base-template/base-template.controller';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
    RequireFeaturePermission,
} from '../../auth/guard/position-access.guard';

@Controller('employees')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class EmployeesController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get('count')
    countAll() {
        return this.countRecords('employees');
    }

    @Get()
    getAllEmployees() {
        return this.getAll('employees');
    }

    @Get(':id')
    getEmployee(@Param('id', ParseIntPipe) id: number) {
        return this.getById('employees', id, 'Employee');
    }

    @Post()
    @RequireFeaturePermission('employees', 'create')
    createEmployee(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_EMPLOYEE', [
            body.full_name,
            body.date_of_birth,
            body.gender,
            body.address,
            body.phone,
            body.email,
            body.position_id,
        ], req.user.id);
    }

    @Put(':id')
    @RequireFeaturePermission('employees', 'edit')
    updateEmployee(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.update(
            'employees',
            'UPDATE_EMPLOYEE',
            id,
            [
                body.full_name,
                body.date_of_birth,
                body.gender,
                body.address,
                body.phone,
                body.email,
                body.position_id,
            ],
            req.user.id,
            'Employee',
        );
    }

    @Delete(':id')
    @RequireFeaturePermission('employees', 'delete')
    deleteEmployee(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.delete(
            'employees',
            'DELETE_EMPLOYEE',
            id,
            req.user.id,
            'Employee',
        );
    }
}
