import { Test, TestingModule } from '@nestjs/testing';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { UsersController } from './users.controller';
import { NotFoundException, UnauthorizedException } from '@nestjs/common';

describe('UsersController', () => {
  let controller: UsersController;
  let query: jest.Mock;
  let queryAsUser: jest.Mock;

  beforeEach(async () => {
    query = jest.fn();
    queryAsUser = jest.fn();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [UsersController],
      providers: [
        {
          provide: DatabaseService,
          useValue: { query, queryAsUser },
        },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<UsersController>(UsersController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  it('updates account fields and leaves a blank password unchanged', async () => {
    query.mockResolvedValueOnce([{ ID: 7 }]);
    queryAsUser.mockResolvedValueOnce({ affectedRows: 1 });

    await controller.updateUser(7, {
      employee_id: 4,
      password: '',
    }, { user: { id: 3 } });

    expect(queryAsUser).toHaveBeenCalledWith(
      'UPDATE ACCOUNTS SET EMPLOYEE_ID = ? WHERE ID = ?',
      [4, 7],
      3,
    );
  });

  it('previews generated usernames using the employee position code', async () => {
    query
      .mockResolvedValueOnce([{ position_code: 'MG' }])
      .mockResolvedValueOnce([]);

    const result = await controller.getUsernamePreview(9);

    expect(result.username).toMatch(/^[A-Z]{3}[1-9]MG$/);
  });

  it('deletes an account using a valid authenticated actor', async () => {
    query
      .mockResolvedValueOnce([{ ID: 7 }])
      .mockResolvedValueOnce([{ ID: 3 }]);
    queryAsUser.mockResolvedValueOnce({ affectedRows: 1 });

    await controller.deleteUser(7, { user: { id: 3 } });

    expect(queryAsUser).toHaveBeenCalledWith(
      'DELETE FROM ACCOUNTS WHERE id = ?',
      [7],
      3,
    );
  });

  it('rejects account deletion when the authenticated actor no longer exists', async () => {
    query
      .mockResolvedValueOnce([{ ID: 7 }])
      .mockResolvedValueOnce([]);

    await expect(
      controller.deleteUser(7, { user: { id: 99 } }),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(queryAsUser).not.toHaveBeenCalled();
  });

  it('rejects deletion of a missing account', async () => {
    query.mockResolvedValueOnce([]);

    await expect(
      controller.deleteUser(7, { user: { id: 3 } }),
    ).rejects.toBeInstanceOf(NotFoundException);

    expect(queryAsUser).not.toHaveBeenCalled();
  });

  it('returns account options for slip forms without exposing passwords', async () => {
    query.mockResolvedValueOnce([
      { id: 3, username: 'warehouse01' },
      { id: 2, username: 'manager01' },
    ]);

    const result = await controller.getSlipOptions();

    expect(query).toHaveBeenCalledWith(
      'SELECT id, username FROM accounts ORDER BY id',
    );
    expect(result).toEqual([
      { id: 3, username: 'warehouse01' },
      { id: 2, username: 'manager01' },
    ]);
  });

  it('returns accounts dynamically based on manager approval roles', async () => {
    query.mockResolvedValueOnce([
      { id: 1, username: 'admin' },
      { id: 2, username: 'manager01' },
    ]);

    const result = await controller.getManagerSlipOptions();

    expect(query).toHaveBeenCalledWith(
      expect.stringContaining("feature_key = 'accounts'"),
    );
    expect(result).toEqual([
      { id: 1, username: 'admin' },
      { id: 2, username: 'manager01' },
    ]);
  });
});
