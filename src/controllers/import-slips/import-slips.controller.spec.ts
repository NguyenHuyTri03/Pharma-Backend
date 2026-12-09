import { Test, TestingModule } from '@nestjs/testing';
import { ForbiddenException } from '@nestjs/common';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { ImportSlipsController } from './import-slips.controller';

describe('ImportSlipsController', () => {
  let controller: ImportSlipsController;
  let query: jest.Mock;

  beforeEach(async () => {
    query = jest.fn();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ImportSlipsController],
      providers: [{ provide: DatabaseService, useValue: { query } }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<ImportSlipsController>(ImportSlipsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  it('rejects edits to a confirmed slip before calling its procedure', async () => {
    query.mockResolvedValueOnce([{ id: 1, status: 1 }]);

    await expect(controller.updateImportSlip(
      1,
      {},
      { user: { id: 2 } },
    )).rejects.toBeInstanceOf(ForbiddenException);

    expect(query).toHaveBeenCalledTimes(1);
  });

  it('passes the selected contract into the import slip procedure', async () => {
    query.mockResolvedValueOnce({ affectedRows: 1 });

    await controller.createImportSlip({
      employee_account_id: 3,
      manager_account_id: 4,
      supplier_id: 5,
      contract_id: 8,
      import_date: '2026-12-10 10:00:00',
      note: null,
      total_amount: 0,
      status: 0,
    }, { user: { id: 2, positionCode: 'MG' } });

    expect(query).toHaveBeenCalledWith(
      'CALL CREATE_IMPORT_SLIP(?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [3, 4, 5, 8, '2026-12-10 10:00:00', null, 0, 0, 2],
    );
  });
});
