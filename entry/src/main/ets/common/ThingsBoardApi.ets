import http from '@ohos.net.http';
import { TelemetryPayload } from './TelemetryCacheService';
import { Device } from '../model/Device';

interface LoginResponse {
  token?: string;
  refreshToken?: string;
}

interface LoginRequest {
  username: string;
  password: string;
}

interface TbDeviceId {
  id?: string;
}

interface TbDevice {
  id?: TbDeviceId;
  name?: string;
  type?: string;
  active?: boolean;
}

interface TbDevicePage {
  data?: TbDevice[];
}

export class ThingsBoardApi {
  private baseUrl: string;
  private token: string = '';

  constructor(baseUrl: string = 'http://localhost:8080') {
    this.baseUrl = this.normalizeBaseUrl(baseUrl);
  }

  setBaseUrl(baseUrl: string): void {
    this.baseUrl = this.normalizeBaseUrl(baseUrl);
  }

  getBaseUrl(): string {
    return this.baseUrl;
  }

  setToken(token: string): void {
    this.token = token;
  }

  getToken(): string {
    return this.token;
  }

  async login(username: string, password: string): Promise<boolean> {
    const loginRequest: LoginRequest = {
      username,
      password
    };
    const response = await this.request('/api/auth/login', http.RequestMethod.POST, JSON.stringify(loginRequest), false);
    const data = JSON.parse(response) as LoginResponse;
    this.token = data.token ?? '';
    return this.token.length > 0;
  }

  async getDevices(pageSize: number = 20, page: number = 0): Promise<Device[]> {
    const response = await this.request(`/api/tenant/devices?pageSize=${pageSize}&page=${page}`, http.RequestMethod.GET);
    const pageData = JSON.parse(response) as TbDevicePage;
    const rows: TbDevice[] = pageData.data ?? [];

    return rows.map((item: TbDevice): Device => {
      return {
        id: item.id?.id ?? '',
        name: item.name ?? 'Unnamed device',
        type: item.type ?? 'default',
        status: item.active ? 'online' : 'offline'
      };
    });
  }

  async uploadTelemetry(deviceToken: string, payload: TelemetryPayload): Promise<boolean> {
    const token = deviceToken.trim();
    if (token.length === 0 || token === 'replace-with-device-token') {
      throw new Error('Device token is not configured');
    }

    await this.request(`/api/v1/${token}/telemetry`, http.RequestMethod.POST, JSON.stringify(payload), false);
    return true;
  }

  async getAlarms(): Promise<string[]> {
    // TODO: Replace this placeholder after the ThingsBoard alarm query scope is decided.
    console.info('ThingsBoardApi.getAlarms placeholder');
    return [
      'High temperature alarm - placeholder',
      'Device offline alarm - placeholder'
    ];
  }

  private async request(path: string, method: http.RequestMethod, body?: string, useToken: boolean = true): Promise<string> {
    const client = http.createHttp();
    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };

    if (useToken && this.token.length > 0) {
      headers['X-Authorization'] = `Bearer ${this.token}`;
    }

    try {
      const result = await client.request(`${this.baseUrl}${path}`, {
        method,
        header: headers,
        extraData: body,
        connectTimeout: 10000,
        readTimeout: 10000
      });
      const responseCode: number = result.responseCode;
      if (responseCode < 200 || responseCode >= 300) {
        throw new Error(`HTTP ${responseCode}: ${result.result ?? ''}`);
      }
      return `${result.result ?? ''}`;
    } finally {
      client.destroy();
    }
  }

  private normalizeBaseUrl(baseUrl: string): string {
    if (baseUrl.endsWith('/')) {
      return baseUrl.substring(0, baseUrl.length - 1);
    }
    return baseUrl;
  }
}
