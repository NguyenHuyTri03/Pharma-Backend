import {
    Injectable,
    OnModuleDestroy,
} from '@nestjs/common';

import {
    createPool,
    Pool,
} from 'mysql2/promise';

import { ConfigService } from '@nestjs/config';

@Injectable()
export class DatabaseService implements OnModuleDestroy {
    private pool: Pool;

    constructor(private configService: ConfigService) {
        this.pool = createPool({
            host: this.configService.get<string>('DB_HOST'),
            port: this.configService.get<number>('DB_PORT'),
            user: this.configService.get<string>('DB_USER'),
            password: this.configService.get<string>('DB_PASSWORD'),
            database: this.configService.get<string>('DB_NAME'),
            waitForConnections: true,
            connectionLimit: 10,
        });
    }

    async query(sql: string, params: any[] = []) {
        const [results] = await this.pool.execute(sql, params);
        return results;
    }

    async queryAsUser(
        sql: string,
        params: any[],
        userId: number,
    ) {
        if (!Number.isSafeInteger(userId) || userId <= 0) {
            throw new Error('Invalid or missing user ID');
        }

        const connection = await this.pool.getConnection();
        let transactionStarted = false;

        try {
            await connection.beginTransaction();
            transactionStarted = true;
            await connection.query('SET @current_user_id = ?', [userId]);

            const [results] = await connection.execute(sql, params);
            await connection.commit();
            transactionStarted = false;
            return results;
        } catch (error) {
            if (transactionStarted) {
                await connection.rollback();
            }
            throw error;
        } finally {
            try {
                await connection.query('SET @current_user_id = NULL');
            } finally {
                connection.release();
            }
        }
    }

    async onModuleDestroy() {
        await this.pool.end();
    }
}