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
} from '../../auth/guard/position-access.guard';

@Controller('departments')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class DepartmentsController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get()
    getAllDepartments() {
        return this.getAll('departments');
    }

    @Get(':id')
    getDepartment(@Param('id', ParseIntPipe) id: number) {
        return this.getById('departments', id, 'Department');
    }

    @Post()
    @RequirePositionCapability('manageAll')
    createDepartment(@Body() body: any, @Req() req: any) {
        return this.create('CREATE_DEPARTMENT', [
            body.name,
            body.phone,
            body.deputy_head_name,
        ], req.user.id);
    }

    @Put(':id')
    @RequirePositionCapability('manageAll')
    updateDepartment(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: any,
        @Req() req: any,
    ) {
        return this.update(
            'departments',
            'UPDATE_DEPARTMENT',
            id,
            [
                body.name,
                body.phone,
                body.deputy_head_name,
            ],
            req.user.id,
            'Department',
        );
    }

    @Delete(':id')
    @RequirePositionCapability('manageAll')
    deleteDepartment(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.delete(
            'departments',
            'DELETE_DEPARTMENT',
            id,
            req.user.id,
            'Department',
        );
    }
}
