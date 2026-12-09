import {
    Controller,
    Get,
    NotFoundException,
    Param,
    ParseIntPipe,
    UseGuards,
} from '@nestjs/common';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';

@Controller('positions')
@UseGuards(JwtAuthGuard)
export class PositionsController {
    constructor(private readonly databaseService: DatabaseService) { }

    @Get()
    getAllPositions() {
        return this.databaseService.query(
            'SELECT position_id AS id, position_id, position_code, full_position_name FROM `position` ORDER BY position_id',
        );
    }

    @Get(':id')
    async getPosition(@Param('id', ParseIntPipe) id: number) {
        const rows = await this.databaseService.query(
            'SELECT position_id AS id, position_id, position_code, full_position_name FROM `position` WHERE position_id = ?',
            [id],
        );

        if (!Array.isArray(rows) || rows.length === 0) {
            throw new NotFoundException('Position not found');
        }

        return rows[0];
    }
}
