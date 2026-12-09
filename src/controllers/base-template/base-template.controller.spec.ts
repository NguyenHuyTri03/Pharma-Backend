import {
  BadRequestException,
  Controller,
  UnauthorizedException,
} from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { BaseTemplateController } from './base-template.controller';
import { DatabaseService } from '../../database/database.service';

@Controller()
class TestableBaseTemplateController extends BaseTemplateController {
  countRecordsForTest(table: string) {
    return this.countRecords(table);
  }

  updateForTest(values: any[], loggedInUserId: number) {
    return this.update(
      'medicines',
      'UPDATE_MEDICINE',
      1,
      values,
      loggedInUserId,
      'Medicine',
    );
  }

  deleteForTest(loggedInUserId: number | undefined) {
    return this.delete(
      'medicines',
      'DELETE_MEDICINE',
      1,
      loggedInUserId,
      'Medicine',
    );
  }
}

describe('BaseTemplateController', () => {
  let controller: TestableBaseTemplateController;
  let query: jest.Mock;

  beforeEach(async () => {
    query = jest.fn().mockResolvedValue([{ total: '12' }]);
    const module: TestingModule = await Test.createTestingModule({
      controllers: [TestableBaseTemplateController],
      providers: [
        {
          provide: DatabaseService,
          useValue: { query },
        },
      ],
    }).compile();

    controller = module.get<TestableBaseTemplateController>(
      TestableBaseTemplateController,
    );
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  it('returns a numeric count instead of database row objects', async () => {
    await expect(controller.countRecordsForTest('medicines')).resolves.toBe(12);
  });

  it('rejects undefined update bindings before querying the database', async () => {
    await expect(controller.updateForTest([undefined], 7))
      .rejects.toBeInstanceOf(BadRequestException);
    expect(query).not.toHaveBeenCalled();
  });

  it('rejects mutations without an authenticated user ID', async () => {
    await expect(controller.deleteForTest(undefined))
      .rejects.toBeInstanceOf(UnauthorizedException);
    expect(query).not.toHaveBeenCalled();
  });
});
