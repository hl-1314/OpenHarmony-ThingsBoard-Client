export interface TelemetryPayload {
  temperature: number;
  humidity: number;
  ts: number;
}

export interface CachedTelemetry {
  id: string;
  data: TelemetryPayload;
  createdAt: number;
  retryCount: number;
}

export class TelemetryCacheService {
  private pendingList: CachedTelemetry[] = [];
  private sequence: number = 0;

  addTelemetry(data: TelemetryPayload): CachedTelemetry {
    const item: CachedTelemetry = {
      id: this.createTelemetryId(),
      data: {
        temperature: data.temperature,
        humidity: data.humidity,
        ts: data.ts
      },
      createdAt: Date.now(),
      retryCount: 0
    };
    this.pendingList.push(item);
    return item;
  }

  getPendingList(): CachedTelemetry[] {
    const result: CachedTelemetry[] = [];
    this.pendingList.forEach((item: CachedTelemetry) => {
      result.push({
        id: item.id,
        data: {
          temperature: item.data.temperature,
          humidity: item.data.humidity,
          ts: item.data.ts
        },
        createdAt: item.createdAt,
        retryCount: item.retryCount
      });
    });
    return result;
  }

  removeTelemetry(id: string): void {
    const nextList: CachedTelemetry[] = [];
    this.pendingList.forEach((item: CachedTelemetry) => {
      if (item.id !== id) {
        nextList.push(item);
      }
    });
    this.pendingList = nextList;
  }

  clear(): void {
    this.pendingList = [];
  }

  getPendingCount(): number {
    return this.pendingList.length;
  }

  private createTelemetryId(): string {
    this.sequence += 1;
    return `${Date.now()}-${this.sequence}`;
  }
}
