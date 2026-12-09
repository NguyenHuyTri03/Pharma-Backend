import { Test, TestingModule } from '@nestjs/testing';
import { BatchesController } from './batches.controller';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';

describe('BatchesController', () => {
  let controller: BatchesController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [BatchesController],
      providers: [
        {
          provide: DatabaseService,
          useValue: {
            query: jest.fn().mockResolvedValue([{ total: '4' }]),
          },
        },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<BatchesController>(BatchesController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  it('returns the expiry count as a number', async () => {
    await expect(controller.checkExpiryCount()).resolves.toBe(4);
  });
});
