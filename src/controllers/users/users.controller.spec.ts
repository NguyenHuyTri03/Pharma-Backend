import { Test, TestingModule } from '@nestjs/testing';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { UsersController } from './users.controller';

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
});
