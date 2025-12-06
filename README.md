# TimeTracker

![Task list](./preview_1.png)
![Timer](./preview_2.png)

After a long and happy time with [Minco](https://www.celmaro.com/minco/), I had to make a change. The app code is based on [pulse](https://github.com/eweren/pulse) and has been cleaned up for easier use.

## Features

- **Menu Bar Integration**: Lives in your menu bar.
- **Auto-Start**: Option to start automatically when you log in.
- **Local Operation**: Data is stored locally on your Mac in a simple JSON file.
- **Webhook**: Sends events to your accounting system.

## Webhook Events

The app generates the following events:

    - time_created (when a new entry is created)
    - time_deleted (when a entry is deleted)
    - time_entry_started (when a timer is started)
    - time_entry_stopped (when a timer is stopped)

## Webhook Payload Example

```json
{
  "event": "time_created",
  "timestamp": "2024-01-15T10:30:00Z",
  "data": {
    "id": "f81d4fae-7dec-11d0-a765-00a0c91e6bf6",
    "name": "Create screenshot for app",
    "tags": "osx, timesinc",
    "total_elapsed_time": 0
  }
}
```

```json
{
  "event": "time_entry_started",
  "timestamp": "2024-01-15T10:30:00Z",
  "data": {
    "id": "f81d4fae-7dec-11d0-a765-00a0c91e6bf6",
    "start_time": "2024-01-15T11:30:19Z",
    "end_time": ""
  }
}
```

```json
{
  "event": "time_entry_stopped",
  "timestamp": "2024-01-15T10:30:00Z",
  "data": {
    "id": "f81d4fae-7dec-11d0-a765-00a0c91e6bf6",
    "start_time": "2024-01-15T11:30:19Z",
    "end_time": "2024-01-15T13:21:20Z"
  }
}
```

## License

This project is licensed under the MIT License - see the LICENSE.txt file for details.
