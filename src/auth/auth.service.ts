import {
    Injectable,
    ConflictException,
    UnauthorizedException,
    BadRequestException,
} from '@nestjs/common';

import { DatabaseService } from '../database/database.service';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';

import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { ChangePasswordDto } from './dto/change-password.dto';

@Injectable()
export class AuthService {
    constructor(
        private database: DatabaseService,
        private jwtService: JwtService,
    ) { }

    async register(dto: RegisterDto) {
        const hashedPassword = await bcrypt.hash(dto.password, 12);

        try {
            const result = await this.database.query(
                `INSERT INTO users (username, password)
         VALUES (?, ?, ?)`,
                [dto.username, dto.email, hashedPassword],
            );

            return {
                message: 'User registered successfully',
            };
        } catch (error) {
            if (error === 'ER_DUP_ENTRY') {
                throw new ConflictException('Email already exists');
            }

            throw error;
        }
    }

    async login(dto: LoginDto) {
        const users: any = await this.database.query(
            'SELECT a.id, a.username, a.password, e.full_name AS employee_name, COALESCE(pp.position_id, p.position_id) AS role_id, COALESCE(pp.position_code, p.position_code) AS position_code FROM accounts a JOIN employees e ON e.id = a.employee_id JOIN `position` p ON p.position_id = e.position_id LEFT JOIN `position` pp ON pp.position_id = a.permission_id WHERE a.username = ?',
            [dto.username],
        );

        const user = users[0];

        if (!user) {
            throw new UnauthorizedException('Invalid credentials');
        }

        const passwordMatches = await bcrypt.compare(
            dto.password,
            user.password,
        );

        if (!passwordMatches) {
            throw new UnauthorizedException('Invalid credentials');
        }

        await this.database.queryAsUser(
            'UPDATE accounts SET last_login_time = CURRENT_TIMESTAMP WHERE id = ?',
            [user.id],
            user.id,
        );

        const token = await this.jwtService.signAsync({
            sub: user.id,
            username: user.username,
            employee_name: user.employee_name,
            position_code: user.position_code,
            role_id: user.role_id,
        });

        return {
            message: 'Login successful',
            access_token: token,
            employee_name: user.employee_name,
            position_code: user.position_code,
        };
    }

    async changePassword(accountId: number, dto: ChangePasswordDto) {
        if (dto.newPassword !== dto.confirmPassword) {
            throw new BadRequestException('Password confirmation does not match');
        }
        if (dto.newPassword === dto.currentPassword) {
            throw new BadRequestException(
                'New password must be different from the current password',
            );
        }

        const accounts: any = await this.database.query(
            'SELECT id, password FROM accounts WHERE id = ?',
            [accountId],
        );
        const account = accounts[0];

        if (!account) {
            throw new UnauthorizedException('Account not found');
        }

        const passwordMatches = await bcrypt.compare(
            dto.currentPassword,
            account.password,
        );
        if (!passwordMatches) {
            throw new UnauthorizedException('Current password is incorrect');
        }

        const hashedPassword = await bcrypt.hash(dto.newPassword, 12);
        await this.database.queryAsUser(
            'UPDATE accounts SET password = ? WHERE id = ?',
            [hashedPassword, accountId],
            accountId,
        );

        return { message: 'Mật khẩu đổi thành công' };
    }
}