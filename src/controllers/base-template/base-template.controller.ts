import {
    BadRequestException,
    Controller,
    ForbiddenException,
    NotFoundException,
    UnauthorizedException,
} from '@nestjs/common';
import { DatabaseService } from '../../database/database.service';

@Controller('base-template')
export class BaseTemplateController {
    constructor(
        protected readonly databaseService: DatabaseService,
    ) { }

    protected async getAll(table: string) {
        return await this.databaseService.query(
            `SELECT * FROM ${table}`
        );
    }

    protected async countRecords(
        table: string,
    ): Promise<number> {
        return this.countByQuery(`SELECT count(*) as total FROM ${table}`);
    }

    protected async countByQuery(query: string): Promise<number> {
        const rows = await this.databaseService.query(query);

        if (!Array.isArray(rows) || rows.length === 0) {
            throw new Error('Count query returned no rows');
        }

        const row: unknown = rows[0];
        if (typeof row !== 'object' || row === null || !('total' in row)) {
            throw new Error('Count query returned an invalid row');
        }

        const rawTotal = row.total;
        if (typeof rawTotal !== 'number' && typeof rawTotal !== 'string') {
            throw new Error('Count query returned an invalid total');
        }

        const total = Number(rawTotal);
        if (!Number.isFinite(total)) {
            throw new Error('Count query returned an invalid total');
        }

        return total;
    }

    protected async getById(
        table: string,
        id: number,
        entityName: string,
    ) {
        const result = await this.databaseService.query(
            `SELECT * FROM ${table} WHERE id = ?`,
            [id],
        );

        if ((result as any[]).length === 0) {
            throw new NotFoundException(
                `${entityName} not found`,
            );
        }

        return result;
    }

    protected async assertDraftRecord(
        table: string,
        id: number,
        entityName: string,
    ): Promise<void> {
        const result = await this.getById(table, id, entityName);
        const row = (result as Array<{ status: number | string }>)[0];
        if (Number(row.status) !== 0) {
            throw new ForbiddenException(
                `Confirmed ${entityName.toLowerCase()}s cannot be modified`,
            );
        }
    }

    protected async create(
        procedure: string,
        values: any[],
        loggedInUserId: number | null | undefined,
    ) {
        this.assertNoUndefinedValues(values, procedure);
        this.assertAuthenticatedUserId(loggedInUserId);

        return await this.databaseService.query(
            `CALL ${procedure}(${values.map(() => '?').join(', ')}, ?)`,
            [...values, loggedInUserId],
        );
    }

    protected async update(
        table: string,
        procedure: string,
        id: number,
        values: any[],
        loggedInUserId: number | null | undefined,
        entityName: string,
    ) {
        this.assertNoUndefinedValues(values, procedure);
        this.assertAuthenticatedUserId(loggedInUserId);
        await this.getById(table, id, entityName);

        return await this.databaseService.query(
            `CALL ${procedure}(${['?', ...values.map(() => '?'), '?'].join(', ')})`,
            [id, ...values, loggedInUserId],
        );
    }

    protected async delete(
        table: string,
        procedure: string,
        id: number,
        loggedInUserId: number | null | undefined,
        entityName: string,
    ) {
        this.assertAuthenticatedUserId(loggedInUserId);
        await this.getById(table, id, entityName);

        return await this.databaseService.query(
            `CALL ${procedure}(?, ?)`,
            [id, loggedInUserId],
        );
    }

    private assertNoUndefinedValues(
        values: any[],
        procedure: string,
    ): void {
        const missingValueIndex = values.findIndex(
            (value) => value === undefined,
        );
        if (missingValueIndex !== -1) {
            throw new BadRequestException(
                `Missing value at position ${missingValueIndex + 1} for ${procedure}`,
            );
        }
    }

    private assertAuthenticatedUserId(
        loggedInUserId: number | null | undefined,
    ): void {
        if (loggedInUserId === undefined || loggedInUserId === null) {
            throw new UnauthorizedException(
                'Authenticated user ID is missing',
            );
        }
    }
}
