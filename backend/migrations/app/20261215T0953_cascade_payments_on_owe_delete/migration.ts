#!/usr/bin/env -S node
import type { Contract as Start } from '../../snapshots/ac5e31093cef2b64554975501615b1e1ce22c6984508bceb0d97433fa391d796/contract';
import startContract from '../../snapshots/ac5e31093cef2b64554975501615b1e1ce22c6984508bceb0d97433fa391d796/contract.json' with { type: 'json' };
import type { Contract as End } from '../../snapshots/df49bd097a38f0007ac5f858d51e78ba3727c3ce927815233b50751fb64cd611/contract';
import endContract from '../../snapshots/df49bd097a38f0007ac5f858d51e78ba3727c3ce927815233b50751fb64cd611/contract.json' with { type: 'json' };
import { Migration, MigrationCLI } from '@prisma/orm-postgres/migration';

export default class M extends Migration<Start, End> {
  override readonly startContractJson = startContract;
  override readonly endContractJson = endContract;

  override get operations() {
    return [
      this.dropConstraint({
        schema: 'public',
        table: 'Payment',
        constraint: 'Payment_oweId_fkey',
        kind: 'foreignKey',
      }),
      this.addForeignKey({
        schema: 'public',
        table: 'Payment',
        foreignKey: {
          name: 'Payment_oweId_fkey',
          columns: ['oweId'],
          references: { schema: 'public', table: 'Owes', columns: ['id'] },
          onDelete: 'cascade',
        },
      }),
    ];
  }
}

MigrationCLI.run(import.meta.url, M);
