import { MqttService, TelemetryPayload } from '../common/MqttService';
import { Device } from '../model/Device';

const DEFAULT_BASE_URL: string = 'http://localhost:8080';
const DEMO_DEVICE_TOKEN: string = 'replace-with-device-token';

@Entry
@Component
struct Index {
  private mqtt: MqttService = new MqttService();

  @State loginState: string = 'Preview mode: API is verified with curl/Postman';
  @State deviceState: string = 'Mock devices loaded for Preview';
  @State alarmState: string = 'Mock alarms for Preview';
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

  private async sendTelemetry(): Promise<void> {
    await this.mqtt.connect(DEFAULT_BASE_URL, DEMO_DEVICE_TOKEN);
    const payload: TelemetryPayload = {
      temperature: 25,
      humidity: 60,
      ts: Date.now()
    };
    await this.mqtt.sendTelemetry(payload);
  }

  build() {
    Column({ space: 16 }) {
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

      Button('Send Telemetry')
        .onClick(() => {
          this.sendTelemetry();
        })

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
      .height(220)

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
      .height(160)
    }
    .width('100%')
    .height('100%')
    .padding(20)
  }
}
