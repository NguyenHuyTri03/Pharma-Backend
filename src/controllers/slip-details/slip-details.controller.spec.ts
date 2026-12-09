import { Test, TestingModule } from '@nestjs/testing';
import { ForbiddenException } from '@nestjs/common';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { SlipDetailsController } from './slip-details.controller';

describe('SlipDetailsController', () => {
  let controller: SlipDetailsController;
  let query: jest.Mock;

  beforeEach(async () => {
    query = jest.fn();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [SlipDetailsController],
      providers: [
        {
          provide: DatabaseService,
          useValue: { query },
        },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<SlipDetailsController>(SlipDetailsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  const body = {
    import_slip_id: 1,
    export_slip_id: null,
    destruction_slip_id: null,
    contract_id: 1,
    medicine_id: 1,
    batch_id: 1,
    quantity: 1,
    total_amount: 10,
  };

  it('allows creating a detail for a draft parent slip', async () => {
    query
      .mockResolvedValueOnce([{ status: 0 }])
      .mockResolvedValueOnce([{ affectedRows: 1 }]);

    await controller.createSlipDetail(body, { user: { id: 1 } });

    expect(query).toHaveBeenLastCalledWith(
      'CALL CREATE_SLIP_DETAIL(?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [1, null, null, 1, 1, 1, 1, 10, 1],
    );
  });

  it.each(['create', 'update', 'delete'])(
    'blocks %s when the parent slip is confirmed',
    async (operation) => {
      if (operation !== 'create') {
        query.mockResolvedValueOnce([{
          import_slip_id: 1,
          export_slip_id: null,
          destruction_slip_id: null,
        }]);
      }
      query.mockResolvedValueOnce([{ status: 1 }]);

      let request: Promise<unknown>;
      if (operation === 'create') {
        request = controller.createSlipDetail(body, { user: { id: 1 } });
      } else if (operation === 'update') {
        request = controller.updateSlipDetail(1, body, { user: { id: 1 } });
      } else {
        request = controller.deleteSlipDetail(1, { user: { id: 1 } });
      }

      await expect(request).rejects.toBeInstanceOf(ForbiddenException);
      expect(query).toHaveBeenCalledTimes(operation === 'create' ? 1 : 2);
    },
  );
});
