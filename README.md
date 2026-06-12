# Harmony ThingsBoard Client

HarmonyOS ArkTS Stage model client project for a ThingsBoard 4.2.1.1 backend.

This directory is the HarmonyOS client project. It is not the ThingsBoard backend.

## Project Layout

```text
entry/src/main/ets/pages/Index.ets
entry/src/main/ets/common/ThingsBoardApi.ets
entry/src/main/ets/common/MqttService.ets
entry/src/main/ets/model/Device.ets
```

- `Index.ets`: Preview-first UI with mock devices and mock alarms.
- `ThingsBoardApi.ets`: HTTP wrapper for login and tenant device list.
- `MqttService.ets`: Placeholder MQTT wrapper. It does not import a device-only MQTT SDK.
- `Device.ets`: Device model used by the page.

## Remote Development Test Notes

The current remote server environment does not have a usable HarmonyOS emulator and there is no HarmonyOS phone connected.

Use this test split:

1. Client UI: validate with DevEco Studio Preview.
2. ThingsBoard HTTP APIs: validate with curl or Postman.
3. MQTT telemetry/RPC: validate with MQTTX or `mosquitto_pub` / `mosquitto_sub`.
4. HAP install/run test: do this later when a real device or working emulator is available.

Do not add dependencies that require a real device just to compile this project.

## Preview

Open `entry/src/main/ets/pages/Index.ets` and use DevEco Studio Preview.

The page intentionally uses mock devices and mock alarms so Preview does not depend on network access, a running emulator, or a real phone.

## HTTP Validation With curl

Replace `http://127.0.0.1:8080` with the reachable ThingsBoard address.

Login:

```powershell
curl.exe -X POST "http://127.0.0.1:8080/api/auth/login" `
  -H "Content-Type: application/json" `
  -d "{\"username\":\"tenant@thingsboard.org\",\"password\":\"tenant\"}"
```

PowerShell token example:

```powershell
$login = curl.exe -s -X POST "http://127.0.0.1:8080/api/auth/login" `
  -H "Content-Type: application/json" `
  -d "{\"username\":\"tenant@thingsboard.org\",\"password\":\"tenant\"}" | ConvertFrom-Json

$token = $login.token
```

Tenant device list:

```powershell
curl.exe "http://127.0.0.1:8080/api/tenant/devices?pageSize=10&page=0" `
  -H "X-Authorization: Bearer $token"
```

Alarm queries are still placeholder code in the client. Decide the target entity/customer scope before wiring the real alarm endpoint.

## MQTT Validation

MQTT is currently a placeholder wrapper in ArkTS. Validate ThingsBoard MQTT separately.

With `mosquitto_pub`:

```powershell
mosquitto_pub -h 127.0.0.1 -p 1883 -u "DEVICE_ACCESS_TOKEN" `
  -t "v1/devices/me/telemetry" `
  -m "{\"temperature\":25,\"humidity\":60}"
```

With `mosquitto_sub` for RPC requests:

```powershell
mosquitto_sub -h 127.0.0.1 -p 1883 -u "DEVICE_ACCESS_TOKEN" `
  -t "v1/devices/me/rpc/request/+"
```

In MQTTX, use:

```text
Host: 127.0.0.1
Port: 1883
Username: DEVICE_ACCESS_TOKEN
Password: empty
```

## Real Device Follow-up

When a real device or working emulator is available:

1. Change `DEFAULT_BASE_URL` in `Index.ets` to a reachable backend URL.
2. Wire `Index.ets` actions back to `ThingsBoardApi`.
3. Replace `MqttService.ets` TODO methods with the selected HarmonyOS MQTT SDK.
4. Build and install the HAP from DevEco Studio.

