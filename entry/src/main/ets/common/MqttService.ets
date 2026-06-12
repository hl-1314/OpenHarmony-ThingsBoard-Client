export interface TelemetryPayload {
  temperature: number;
  humidity: number;
  ts: number;
}

export class MqttService {
  private connected: boolean = false;

  async connect(serverUrl: string, deviceToken: string): Promise<void> {
    // TODO: Replace this placeholder with a real HarmonyOS MQTT SDK.
    this.connected = true;
    console.info(`MQTT connect placeholder. server=${serverUrl}, token=${deviceToken}`);
  }

  async disconnect(): Promise<void> {
    // TODO: Disconnect the real MQTT client.
    this.connected = false;
    console.info('MQTT disconnect placeholder');
  }

  async sendTelemetry(payload: TelemetryPayload): Promise<void> {
    // TODO: Publish telemetry to ThingsBoard topic v1/devices/me/telemetry.
    console.info(`MQTT telemetry placeholder. connected=${this.connected}, payload=${JSON.stringify(payload)}`);
  }

  async subscribeRpc(callback?: (command: string) => void): Promise<void> {
    // TODO: Subscribe to ThingsBoard RPC topic v1/devices/me/rpc/request/+.
    console.info('MQTT subscribe RPC placeholder');
    callback?.('placeholder-rpc-command');
  }

  async sendRpcCommand(command: string, payload: string = ''): Promise<void> {
    // TODO: Send an RPC response or command with the selected MQTT SDK.
    console.info(`MQTT RPC command placeholder. command=${command}, payload=${payload}`);
  }
}
