import { Test, TestingModule } from '@nestjs/testing';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { ExportSlipsController } from './export-slips.controller';

describe('ExportSlipsController', () => {
  let controller: ExportSlipsController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ExportSlipsController],
      providers: [{ provide: DatabaseService, useValue: { query: jest.fn() } }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<ExportSlipsController>(ExportSlipsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
