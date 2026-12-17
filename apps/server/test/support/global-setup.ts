import { MongoMemoryReplSet } from 'mongodb-memory-server';

declare global {
  var __MONGOD__: MongoMemoryReplSet | undefined;
}

/** One in-memory MongoDB replica set (transactions) for the whole e2e run; workers inherit MONGODB_URI. */
export default async function globalSetup(): Promise<void> {
  const mongod = await MongoMemoryReplSet.create({ replSet: { count: 1 } });
  globalThis.__MONGOD__ = mongod;
  process.env.MONGODB_URI = mongod.getUri('nearbae-test');
}
