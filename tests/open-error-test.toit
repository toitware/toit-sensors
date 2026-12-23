// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/LICENSE file.

import expect show *
import sensors.temperature
import sensors.providers

NAME ::= "toitware/sensors/test/open-error"
MAJOR ::= 1
MINOR ::= 0

// The number of sensors that are open.
open-count := 0

class TemperatureSensor implements providers.TemperatureSensor-v1:
  constructor:
    // Opening a sensor takes some time.
    sleep --ms=20
    if open-count != 0: throw "ALREADY_IN_USE"
    open-count++

  temperature-read -> float?:
    return 21.5

  close -> none:
    open-count--

main:
  is-connected := false
  provider := providers.Provider NAME
      --major=MAJOR
      --minor=MINOR
      --open=::
        if not is-connected: throw "NOT_CONNECTED"
        TemperatureSensor
      --close=:: it.close
      --handlers=[providers.TemperatureHandler-v1]
  provider.install

  test-missing-sensor --connect=(: is-connected = true)
  test-simultaneous
  provider.uninstall

test-missing-sensor [--connect]:
  // The stack trace on the console is expected.
  client := temperature.v1
  expect-throw "SENSOR_NOT_AVAILABLE": client.read
  client.close

  // The next client works if the sensor is there.
  connect.call
  client = temperature.v1
  expect-equals 21.5 client.read
  expect-equals 1 open-count
  client.close
  expect-equals 0 open-count

/// Two clients that are opened at the same time share the sensor.
test-simultaneous:
  first/temperature.TemperatureService-v1? := null
  second/temperature.TemperatureService-v1? := null
  Task.group [
    :: first = temperature.v1,
    :: second = temperature.v1,
  ]
  expect-equals 21.5 first.read
  first.close
  // The second one still works.
  expect-equals 21.5 second.read
  expect-equals 1 open-count
  second.close
  expect-equals 0 open-count
