import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { ConfigModule } from '@nestjs/config';
import { DatabaseModule } from './database/database.module';
import { DatabaseController } from './controllers/database/database.controller';
import { AuthModule } from './auth/auth.module';
import { JwtAuthGuard } from './auth/guard/jwt-auth.guard';
import { UsersController } from './controllers/users/users.controller';
import { MedicinesController } from './controllers/medicines/medicines.controller';
import { DepartmentsController } from './controllers/departments/departments.controller';
import { EmployeesController } from './controllers/employees/employees.controller';
import { BaseTemplateController } from './controllers/base-template/base-template.controller';
import { BatchesController } from './controllers/batches/batches.controller';
import { ContractsController } from './controllers/contracts/contracts.controller';
import { ExportSlipsController } from './controllers/export-slips/export-slips.controller';
import { ImportSlipsController } from './controllers/import-slips/import-slips.controller';
import { SlipDetailsController } from './controllers/slip-details/slip-details.controller';
import { SuppliersController } from './controllers/suppliers/suppliers.controller';
import { TerminationSlipsController } from './controllers/termination-slips/termination-slips.controller';
import { PositionsController } from './controllers/positions/positions.controller';
import { PositionAccessGuard } from './auth/guard/position-access.guard';
import { DashboardController } from './controllers/dashboard/dashboard.controller';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
    }),
    DatabaseModule,
    AuthModule,
  ],
  controllers: [AppController, DatabaseController, UsersController, MedicinesController, DepartmentsController, EmployeesController, BaseTemplateController, BatchesController, ContractsController, ExportSlipsController, ImportSlipsController, SlipDetailsController, SuppliersController, TerminationSlipsController, PositionsController, DashboardController],
  providers: [AppService, JwtAuthGuard, PositionAccessGuard],
})
export class AppModule { }
