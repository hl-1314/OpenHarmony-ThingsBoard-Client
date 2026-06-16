import { ThingsBoardApi } from '../common/ThingsBoardApi';
import { CachedTelemetry, TelemetryCacheService, TelemetryPayload } from '../common/TelemetryCacheService';
import { Device } from '../model/Device';

const DEFAULT_BASE_URL: string = 'http://localhost:8080';
const DEMO_DEVICE_TOKEN: string = 'replace-with-device-token';

@Entry
@Component
struct Index {
  private api: ThingsBoardApi = new ThingsBoardApi(DEFAULT_BASE_URL);
  private telemetryCache: TelemetryCacheService = new TelemetryCacheService();

  @State loginState: string = 'Preview mode: API is verified with curl/Postman';
  @State deviceState: string = 'Mock devices loaded for Preview';
  @State alarmState: string = 'Mock alarms for Preview';
  @State telemetryState: string = 'Preview demo: send caches failed telemetry, retry simulates recovery.';
  @State pendingTelemetryCount: number = 0;
  @State devices: Device[] = [
    {
      id: 'device-001',
      name: 'Temperature Sensor',
      status: 'online',
      type: 'sensor'
    },
    {
      id: 'device-002',
      name: 'Gateway A',
      status: 'offline',
      type: 'gateway'
    }
  ];
  @State alarms: string[] = [
    'High temperature alarm - demo',
    'Device offline alarm - demo'
  ];

  private login(): void {
    this.loginState = 'Preview login clicked. Real login is tested through ThingsBoardApi/curl.';
  }

  private loadDevices(): void {
    this.deviceState = `${this.devices.length} mock device(s) loaded`;
  }

  private loadAlarms(): void {
    this.alarmState = 'Mock alarm list refreshed';
  }

  private updatePendingCount(): void {
    this.pendingTelemetryCount = this.telemetryCache.getPendingCount();
  }

  private isPreviewToken(): boolean {
    return DEMO_DEVICE_TOKEN === 'replace-with-device-token';
  }

  private createTelemetryPayload(): TelemetryPayload {
    return {
      temperature: 25,
      humidity: 60,
      ts: Date.now()
    };
  }

  private async sendTelemetry(): Promise<void> {
    const payload: TelemetryPayload = this.createTelemetryPayload();

    if (this.isPreviewToken()) {
      this.telemetryCache.addTelemetry(payload);
      this.updatePendingCount();
      this.telemetryState = `Preview upload failed and cached. Pending: ${this.pendingTelemetryCount}`;
      return;
    }

    try {
      await this.api.uploadTelemetry(DEMO_DEVICE_TOKEN, payload);
      this.telemetryState = `Telemetry uploaded. ts=${payload.ts}`;
    } catch (error) {
      this.telemetryCache.addTelemetry(payload);
      this.updatePendingCount();
      this.telemetryState = `Upload failed. Cached locally. Pending: ${this.pendingTelemetryCount}`;
      console.error(`Telemetry upload failed: ${JSON.stringify(error)}`);
    }
  }

  private async retryUpload(): Promise<void> {
    const pendingList: CachedTelemetry[] = this.telemetryCache.getPendingList();
    if (pendingList.length === 0) {
      this.telemetryState = 'No pending telemetry to retry.';
      this.updatePendingCount();
      return;
    }

    if (this.isPreviewToken()) {
      pendingList.forEach((item: CachedTelemetry) => {
        this.telemetryCache.removeTelemetry(item.id);
      });
      this.updatePendingCount();
      this.telemetryState = `Preview retry succeeded. Uploaded ${pendingList.length} cached item(s).`;
      return;
    }

    let successCount: number = 0;
    for (let index = 0; index < pendingList.length; index++) {
      const item: CachedTelemetry = pendingList[index];
      try {
        await this.api.uploadTelemetry(DEMO_DEVICE_TOKEN, item.data);
        this.telemetryCache.removeTelemetry(item.id);
        successCount += 1;
      } catch (error) {
        console.error(`Retry telemetry failed. id=${item.id}, error=${JSON.stringify(error)}`);
        break;
      }
    }

    this.updatePendingCount();
    if (successCount === pendingList.length) {
      this.telemetryState = `Retry finished. Uploaded ${successCount} item(s).`;
    } else if (successCount > 0) {
      this.telemetryState = `Retry partially finished. Uploaded ${successCount}, pending: ${this.pendingTelemetryCount}`;
    } else {
      this.telemetryState = `Retry failed. Pending: ${this.pendingTelemetryCount}`;
    }
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Text('Harmony ThingsBoard Client')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)

        Text(`Server: ${DEFAULT_BASE_URL}`)
          .fontSize(14)
          .fontColor(Color.Gray)

        Text(this.loginState)
          .fontSize(14)

        Row({ space: 12 }) {
          Button('Login')
            .onClick(() => {
              this.login();
            })

          Button('Get Devices')
            .onClick(() => {
              this.loadDevices();
            })
        }

        Text(`Pending telemetry count: ${this.pendingTelemetryCount}`)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)

        Row({ space: 12 }) {
          Button('Send Telemetry')
            .onClick(() => {
              this.sendTelemetry();
            })

          Button('Retry Upload')
            .onClick(() => {
              this.retryUpload();
            })
        }

        Text(this.telemetryState)
          .fontSize(13)
          .fontColor(Color.Gray)

        Text(this.deviceState)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)

        List({ space: 8 }) {
          ForEach(this.devices, (device: Device) => {
            ListItem() {
              Row() {
                Column({ space: 4 }) {
                  Text(device.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                  Text(`${device.type} / ${device.id}`)
                    .fontSize(12)
                    .fontColor(Color.Gray)
                }
                .layoutWeight(1)

                Text(device.status)
                  .fontSize(14)
                  .fontColor(device.status === 'online' ? Color.Green : Color.Red)
              }
              .width('100%')
              .padding(12)
            }
          }, (device: Device): string => device.id)
        }
        .width('100%')
        .height(180)

        Row({ space: 12 }) {
          Text('Alarms')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)

          Button('Refresh')
            .onClick(() => {
              this.loadAlarms();
            })
        }

        Text(this.alarmState)
          .fontSize(14)
          .fontColor(Color.Gray)

        List({ space: 8 }) {
          ForEach(this.alarms, (alarm: string) => {
            ListItem() {
              Text(alarm)
                .fontSize(14)
                .padding(12)
            }
          }, (alarm: string): string => alarm)
        }
        .width('100%')
        .height(140)
      }
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .height('100%')
  }
}
