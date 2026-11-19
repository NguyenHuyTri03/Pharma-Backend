import {
    Injectable,
    ConflictException,
    UnauthorizedException,
} from '@nestjs/common';

import { DatabaseService } from '../database/database.service';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';

import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';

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
            if (error.code === 'ER_DUP_ENTRY') {
                throw new ConflictException('Email already exists');
            }

            throw error;
        }
    }

    async login(dto: LoginDto) {
        const users: any = await this.database.query(
            'SELECT * FROM accounts WHERE id = ?',
            [dto.userid],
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

        const token = await this.jwtService.signAsync({
            sub: user.id,
            email: user.email,
        });

        return {
            message: 'Login successful',
            access_token: token,
        };
    }
}