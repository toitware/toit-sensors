// Copyright (C) 2025 Toit contributors.
// Use of this source code is governed by an MIT-style license that can be
// found in the LICENSE file.

import system.services

abstract class Handler_ implements services.ServiceHandler:
  // Null while no client is connected, or if the sensor couldn't be opened.
  sensor_/any := null

  open-sensor_ -> any:
    if not sensor_: throw "SENSOR_NOT_AVAILABLE"
    return sensor_

  abstract selector -> services.ServiceSelector
  abstract handle index/int arguments/any --gid/int --client/int -> any
