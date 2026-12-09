import { Test, TestingModule } from '@nestjs/testing';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import { SuppliersController } from './suppliers.controller';

describe('SuppliersController', () => {
  let controller: SuppliersController;
  let databaseService: { query: jest.Mock };

  beforeEach(async () => {
    databaseService = { query: jest.fn() };
    const module: TestingModule = await Test.createTestingModule({
      controllers: [SuppliersController],
      providers: [{ provide: DatabaseService, useValue: databaseService }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = module.get<SuppliersController>(SuppliersController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  it('passes SQL NULL for omitted optional fields when creating a supplier', async () => {
    await controller.createSupplier(
      { name: 'Test Supplier' },
      { user: { id: 1 } },
    );

    expect(databaseService.query).toHaveBeenCalledWith(
      'CALL CREATE_SUPPLIER(?, ?, ?, ?)',
      ['Test Supplier', null, null, 1],
    );
  });

  it('rejects supplier creation when the authenticated user ID is missing', async () => {
    await expect(
      controller.createSupplier(
        { name: 'Test Supplier', tax_code: '123', phone: '5551234' },
        { user: {} },
      ),
    ).rejects.toThrow('Authenticated user ID is missing');

    expect(databaseService.query).not.toHaveBeenCalled();
  });
});
