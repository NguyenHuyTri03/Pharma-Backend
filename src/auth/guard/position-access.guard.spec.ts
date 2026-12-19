import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { DatabaseService } from '../../database/database.service';
import { PositionAccessGuard, PositionCapability } from './position-access.guard';

describe('PositionAccessGuard', () => {
    const createGuard = (
        capability: PositionCapability,
        positionCode: string,
        body: Record<string, unknown> = {},
    ) => {
        const request = { user: { id: 12 }, body };
        const reflector = {
            getAllAndOverride: jest.fn().mockReturnValue(capability),
        };
        const database = {
            query: jest.fn().mockResolvedValue([{ position_code: positionCode }]),
        };
        const context = {
            getHandler: jest.fn(),
            getClass: jest.fn(),
            switchToHttp: () => ({ getRequest: () => request }),
        } as unknown as ExecutionContext;

        return {
            guard: new PositionAccessGuard(
                reflector as unknown as Reflector,
                database as unknown as DatabaseService,
            ),
            context,
        };
    };

    it.each(['AD', 'MG'])('%s can manage all resources', async (positionCode) => {
        const { guard, context } = createGuard('manageAll', positionCode);
        await expect(guard.canActivate(context)).resolves.toBe(true);
    });

    it('does not allow storage employees to manage all resources', async () => {
        const { guard, context } = createGuard('manageAll', 'SE');
        await expect(guard.canActivate(context)).rejects.toThrow(ForbiddenException);
    });

    it('allows storage employees to manage slips in draft status', async () => {
        const { guard, context } = createGuard('manageSlips', 'SE', { status: 0 });
        await expect(guard.canActivate(context)).resolves.toBe(true);
    });

    it('prevents storage employees from changing slip status', async () => {
        const { guard, context } = createGuard('manageSlips', 'SE', { status: 1 });
        await expect(guard.canActivate(context)).rejects.toThrow(ForbiddenException);
    });

    it('allows every valid role to view feature data', async () => {
        const request = { user: { id: 12 } };
        const reflector = {
            getAllAndOverride: jest
                .fn()
                .mockReturnValueOnce({ feature: 'medicines', action: 'view' })
                .mockReturnValueOnce(undefined),
        };
        const database = {
            query: jest.fn().mockResolvedValue([
                { role_id: 12, position_code: 'SE' },
            ]),
        };
        const context = {
            getHandler: jest.fn(),
            getClass: jest.fn(),
            switchToHttp: () => ({ getRequest: () => request }),
        } as unknown as ExecutionContext;
        const guard = new PositionAccessGuard(
            reflector as unknown as Reflector,
            database as unknown as DatabaseService,
        );

        await expect(guard.canActivate(context)).resolves.toBe(true);
    });
});
