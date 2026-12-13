import { Test, TestingModule } from '@nestjs/testing';
import { AuthService } from './auth.service';
import { DatabaseService } from '../database/database.service';
import { JwtService } from '@nestjs/jwt';
import { UnauthorizedException } from '@nestjs/common';
import * as bcrypt from 'bcrypt';

jest.mock('bcrypt', () => ({
  compare: jest.fn(),
  hash: jest.fn(),
}));

describe('AuthService', () => {
  let service: AuthService;
  let database: {
    query: jest.Mock;
    queryAsUser: jest.Mock;
  };
  let jwtService: {
    signAsync: jest.Mock;
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    database = {
      query: jest.fn(),
      queryAsUser: jest.fn(),
    };
    jwtService = {
      signAsync: jest.fn().mockResolvedValue('signed-token'),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: DatabaseService, useValue: database },
        { provide: JwtService, useValue: jwtService },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
  });

  it('updates last login time after successful authentication', async () => {
    database.query.mockResolvedValue([{
      id: 7,
      username: 'test-user',
      password: 'hashed-password',
      employee_name: 'Test User',
      position_code: 'AD',
    }]);
    database.queryAsUser.mockResolvedValue({ affectedRows: 1 });
    jest.mocked(bcrypt.compare).mockResolvedValue(true);

    const result = await service.login({
      username: 'test-user',
      password: 'password',
    });

    expect(database.queryAsUser).toHaveBeenCalledWith(
      'UPDATE accounts SET last_login_time = CURRENT_TIMESTAMP WHERE id = ?',
      [7],
      7,
    );
    expect(result.access_token).toBe('signed-token');
  });

  it('does not update last login time when credentials are invalid', async () => {
    database.query.mockResolvedValue([{
      id: 7,
      username: 'test-user',
      password: 'hashed-password',
    }]);
    jest.mocked(bcrypt.compare).mockResolvedValue(false);

    await expect(service.login({
      username: 'test-user',
      password: 'wrong-password',
    })).rejects.toBeInstanceOf(UnauthorizedException);

    expect(database.queryAsUser).not.toHaveBeenCalled();
  });
});
