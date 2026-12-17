import 'dotenv/config';
import { definePrismaConfig } from '@prisma/cli-engine';
import { defineConfig as ormConfig } from '@prisma/orm-postgres/config';

const databaseUrl = process.env['DATABASE_URL'];

if (!databaseUrl) {
  throw new Error('DATABASE_URL must be set in the backend environment.');
}

const connection = new URL(databaseUrl);

if (
  connection.hostname.endsWith('.render.com') &&
  !connection.searchParams.has('sslmode')
) {
  connection.searchParams.set('sslmode', 'require');
}

export default definePrismaConfig({
  orm: ormConfig({
    contract: './src/prisma/contract.prisma',
    db: {
      connection: connection.toString(),
    },
  }),
});
