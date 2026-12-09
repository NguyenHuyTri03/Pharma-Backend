import { ExecutionContext } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { JwtAuthGuard } from './jwt-auth.guard';

describe('JwtAuthGuard', () => {
    it('maps the JWT subject to request.user.id', async () => {
        const request: { headers: Record<string, string>; user?: unknown } = {
            headers: { authorization: 'Bearer test-token' },
        };
        const jwtService = {
            verifyAsync: jest.fn().mockResolvedValue({
                sub: 7,
                username: 'admin',
            }),
        };
        const guard = new JwtAuthGuard(jwtService as unknown as JwtService);
        const context = {
            switchToHttp: () => ({
                getRequest: () => request,
            }),
        } as ExecutionContext;

        await expect(guard.canActivate(context)).resolves.toBe(true);
        expect(request.user).toEqual({
            sub: 7,
            username: 'admin',
            id: 7,
        });
    });
});
