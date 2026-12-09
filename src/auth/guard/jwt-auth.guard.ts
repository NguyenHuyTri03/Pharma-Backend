import {
    Injectable,
    CanActivate,
    ExecutionContext,
    UnauthorizedException,
} from '@nestjs/common';

import { JwtService } from '@nestjs/jwt';

@Injectable()
export class JwtAuthGuard implements CanActivate {
    constructor(private jwtService: JwtService) { }

    async canActivate(context: ExecutionContext): Promise<boolean> {
        const request = context.switchToHttp().getRequest();

        const authHeader = request.headers.authorization;

        const [type, token] = authHeader?.split(' ') ?? [];

        if (type !== 'Bearer' || !token) {
            throw new UnauthorizedException('Token required');
        }

        let payload: Record<string, unknown>;
        try {
            payload = await this.jwtService.verifyAsync(token);
        } catch {
            throw new UnauthorizedException('Invalid or expired token');
        }

        const accountId = Number(payload.sub ?? payload.id);
        if (!Number.isSafeInteger(accountId) || accountId <= 0) {
            throw new UnauthorizedException(
                'Token does not contain a valid account ID',
            );
        }

        request.user = {
            ...payload,
            id: accountId,
        };
        return true;
    }
}