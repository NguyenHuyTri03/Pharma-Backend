import { Controller, Get, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { DatabaseService } from '../../database/database.service';

@Controller('dashboard')
@UseGuards(JwtAuthGuard)
export class DashboardController {
    constructor(private readonly databaseService: DatabaseService) {}

    @Get('data')
    async getDashboardData() {
        const [medicineCount, employeeCount, batchCount, medicines, batches] =
            await Promise.all([
                this.databaseService.query(
                    'SELECT COUNT(*) AS total FROM medicines',
                ),
                this.databaseService.query(
                    'SELECT COUNT(*) AS total FROM employees',
                ),
                this.databaseService.query(
                    'SELECT COUNT(*) AS total FROM batches',
                ),
                this.databaseService.query('SELECT * FROM medicines'),
                this.databaseService.query('SELECT * FROM batches'),
            ]);

        return {
            medicineCount: this.toCount(medicineCount),
            employeeCount: this.toCount(employeeCount),
            batchCount: this.toCount(batchCount),
            medicines,
            batches,
        };
    }

    private toCount(rows: unknown): number {
        if (!Array.isArray(rows) || rows.length !== 1) return 0;
        const row = rows[0];
        if (typeof row !== 'object' || row === null || !('total' in row)) {
            return 0;
        }
        const raw = (row as { total: number | string }).total;
        const count = Number(raw);
        return Number.isFinite(count) ? count : 0;
    }
}
