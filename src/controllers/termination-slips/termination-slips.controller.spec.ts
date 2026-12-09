import { Test, TestingModule } from '@nestjs/testing';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { TerminationSlipsController } from './termination-slips.controller';

describe('TerminationSlipsController', () => {
  let controller: TerminationSlipsController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [TerminationSlipsController],
      providers: [{ provide: DatabaseService, useValue: { query: jest.fn() } }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<TerminationSlipsController>(TerminationSlipsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
