import {
    BadRequestException,
    Controller, Get, Post, Put, Delete,
    ForbiddenException, NotFoundException,
    Param, Body, ParseIntPipe, Req, UseGuards,
} from '@nestjs/common';
import { BaseTemplateController } from '../base-template/base-template.controller';
import { DatabaseService } from '../../database/database.service';
import { JwtAuthGuard } from '../../auth/guard/jwt-auth.guard';
import {
    PositionAccessGuard,
    RequirePositionCapability,
} from '../../auth/guard/position-access.guard';

type ParentSlipKey =
    | 'import_slip_id'
    | 'export_slip_id'
    | 'destruction_slip_id';

type SlipDetailBody = {
    import_slip_id: number | null;
    export_slip_id: number | null;
    destruction_slip_id: number | null;
    contract_id: number | null;
    medicine_id: number;
    batch_id: number;
    quantity: number;
    total_amount: number;
};

type SlipDetailReferences = Pick<
    SlipDetailBody,
    ParentSlipKey
>;

const parentSlipTables: Record<ParentSlipKey, string> = {
    import_slip_id: 'import_slips',
    export_slip_id: 'export_slips',
    destruction_slip_id: 'termination_slips',
};

@Controller('slip-details')
@UseGuards(JwtAuthGuard, PositionAccessGuard)
export class SlipDetailsController extends BaseTemplateController {
    constructor(databaseService: DatabaseService) {
        super(databaseService);
    }

    @Get()
    getAllSlipDetails() {
        return this.getAll('slip_details');
    }

    @Get(':id')
    getSlipDetail(@Param('id', ParseIntPipe) id: number) {
        return this.getById('slip_details', id, 'Slip detail');
    }

    private getParentReference(
        values: SlipDetailReferences,
    ): { key: ParentSlipKey; id: number } {
        const references = (Object.keys(parentSlipTables) as ParentSlipKey[])
            .flatMap((key) => {
                const value = values[key];
                if (value === null || value === undefined) {
                    return [];
                }

                const id = Number(value);
                if (!Number.isInteger(id) || id <= 0) {
                    throw new BadRequestException('Invalid parent slip ID');
                }

                return [{ key, id }];
            });

        if (references.length !== 1) {
            throw new BadRequestException(
                'A slip detail must reference exactly one parent slip',
            );
        }

        return references[0];
    }

    private validateContractReference(
        body: SlipDetailBody,
        parent: { key: ParentSlipKey; id: number },
    ): void {
        if (parent.key === 'import_slip_id') {
            const contractId = Number(body.contract_id);
            if (!Number.isInteger(contractId) || contractId <= 0) {
                throw new BadRequestException(
                    'An import detail must reference a contract',
                );
            }
            return;
        }

        if (body.contract_id !== null && body.contract_id !== undefined) {
            throw new BadRequestException(
                'Only import details can reference a contract',
            );
        }
    }

    private async assertDraftParent(
        reference: { key: ParentSlipKey; id: number },
    ): Promise<void> {
        const table = parentSlipTables[reference.key];
        const rows = await this.databaseService.query(
            `SELECT status FROM ${table} WHERE id = ?`,
            [reference.id],
        );

        if (!Array.isArray(rows) || rows.length === 0) {
            throw new NotFoundException('Parent slip not found');
        }

        const row = rows[0] as { status: number | string };
        if (Number(row.status) !== 0) {
            throw new ForbiddenException(
                'Slip details can only be modified while the parent slip is a draft',
            );
        }
    }

    private async getReferencesForDetail(
        id: number,
    ): Promise<SlipDetailReferences> {
        const rows = await this.databaseService.query(
            'SELECT import_slip_id, export_slip_id, destruction_slip_id FROM slip_details WHERE id = ?',
            [id],
        );

        if (!Array.isArray(rows) || rows.length === 0) {
            throw new NotFoundException('Slip detail not found');
        }

        return rows[0] as SlipDetailReferences;
    }

    @Post()
    @RequirePositionCapability('manageSlips')
    async createSlipDetail(
        @Body() body: SlipDetailBody,
        @Req() req: any,
    ) {
        const parent = this.getParentReference(body);
        this.validateContractReference(body, parent);
        await this.assertDraftParent(parent);

        return this.create('CREATE_SLIP_DETAIL', [
            body.import_slip_id,
            body.export_slip_id,
            body.destruction_slip_id,
            body.contract_id,
            body.medicine_id,
            body.batch_id,
            body.quantity,
            body.total_amount,
        ], req.user.id);
    }

    @Put(':id')
    @RequirePositionCapability('manageSlips')
    updateSlipDetail(
        @Param('id', ParseIntPipe) id: number,
        @Body() body: SlipDetailBody,
        @Req() req: any,
    ) {
        return this.updateDraftSlipDetail(id, body, req);
    }

    private async updateDraftSlipDetail(
        id: number,
        body: SlipDetailBody,
        req: any,
    ) {
        const existingReference = this.getParentReference(
            await this.getReferencesForDetail(id),
        );
        const requestedReference = this.getParentReference(body);
        this.validateContractReference(body, requestedReference);

        if (
            existingReference.key !== requestedReference.key
            || existingReference.id !== requestedReference.id
        ) {
            throw new BadRequestException(
                'A slip detail cannot be moved to another parent slip',
            );
        }

        await this.assertDraftParent(existingReference);

        return this.update(
            'slip_details',
            'UPDATE_SLIP_DETAIL',
            id,
            [
                body.import_slip_id,
                body.export_slip_id,
                body.destruction_slip_id,
                body.contract_id,
                body.medicine_id,
                body.batch_id,
                body.quantity,
                body.total_amount,
            ],
            req.user.id,
            'Slip detail',
        );
    }

    @Delete(':id')
    @RequirePositionCapability('manageSlips')
    deleteSlipDetail(
        @Param('id', ParseIntPipe) id: number,
        @Req() req: any,
    ) {
        return this.deleteDraftSlipDetail(id, req);
    }

    private async deleteDraftSlipDetail(id: number, req: any) {
        const parentReference = this.getParentReference(
            await this.getReferencesForDetail(id),
        );
        await this.assertDraftParent(parentReference);

        return this.delete(
            'slip_details',
            'DELETE_SLIP_DETAIL',
            id,
            req.user.id,
            'Slip detail',
        );
    }
}
