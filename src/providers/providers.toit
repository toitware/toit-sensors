// Copyright (C) 2025 Toit contributors.
// Use of this source code is governed by an MIT-style license that can be
// found in the LICENSE file.

import monitor
import system.services

import .distance
import .handler-base_
import .humidity
import .pressure
import .temperature

export *

class Provider extends services.ServiceProvider:
  handlers_/List
  count_/int := 0
  open_/Lambda
  close_/Lambda
  sensor_/any := null
  // Opening and closing a sensor can take time, and other clients can be opened
  // or closed meanwhile.
  mutex_/monitor.Mutex ::= monitor.Mutex

  constructor name/string
      --major/int
      --minor/int
      --patch/int=0
      --tags=null
      --open/Lambda
      --close/Lambda
      --handlers/List:
    handlers_ = handlers
    open_ = open
    close_ = close
    super name --major=major --minor=minor --patch=patch --tags=tags
    handlers.do: | handler/Handler_ |
      provides handler.selector --handler=handler

  on-opened client/int -> none:
    super client
    // The client is closed later, even if the sensor can't be opened.
    count_++
    mutex_.do:
      if not sensor_: set-sensor_ open_.call

  on-closed client/int -> none:
    count_--
    mutex_.do:
      if count_ == 0 and sensor_:
        sensor := sensor_
        set-sensor_ null
        close_.call sensor

  set-sensor_ sensor/any -> none:
    sensor_ = sensor
    handlers_.do: | handler/Handler_ |
      handler.sensor_ = sensor
