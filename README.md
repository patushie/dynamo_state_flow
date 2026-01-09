# dynamo_state_flow

Dynamo State Flow is a lightweight, highly customizable Flutter widget for visualizing multi-step 
processes, workflows, or progress trackers. It automatically handles step labeling, 
responsive visibility for mobile/desktop, and state transitions (e.g., order tracking, 
approval flows, onboarding, project pipelines) with a modern Material Design look.

Optimized for desktop, tablets, and small-screen apps; android, iOS, and web.

[![pub package](https://img.shields.io/pub/v/dynamo_state_flow.svg)](https://pub.dev/packages/dynamo_state_flow)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

## 🌟 Features

* Horizontal/Vertical stepper with dynamic step count
* Customizable visible step view.
* Optional step labels (show/hide toggle)
* Fully responsive (adapts to screen size)
* Custom label mapping via callback
* Clean, minimal UI with smooth animations

## 📦 Installation

Add the dependency to your `pubspec.yaml`:

```yaml
dependencies:
  dynamo_state_flow: ^1.0.0
```
Or run:

```flutter pub add dynamo_state_flow```

## 🚀 Usage

Import the library

```import 'package:dynamo_state_flow/dynamo_state_flow.dart';```


```
    DynamoStateFlow(
      allSteps: allWorkflowSteps,
      isHorizontal: true,
      index: selectedStep,
      visibleCount: DynamoCommons.isMobile(context) ? 4 : 6,
      showLabelMode: showStateLabel,
      findActionStepBySystemStepNo: (int index) {
        switch (index) {
          case 1:
            return "New";
          case 2:
            return "Documents";
          case 3:
            return "Approval";
        }
      },
    ),
```

Implementation Tips

    ReadOnly TextFields: When using a TextField as a trigger, set readOnly: true. 
    This prevents the system keyboard from overlapping your beautiful calendar.

    Event Handling: In scheduler mode, the onShowDetailsPressed returns a list of events. 
    You can use this to show a detail sheet or a custom popup with event description details.

## 🧪 Example

A complete working example is available in /example, showcasing:

* Datepicker
* Timepicker
* Date & Time Picker
* Scheduler

## 🎥 Demo

![Desktop No Label](https://raw.githubusercontent.com/patushie/dynamo_state_flow/main/assets/desktop_no_state_label.png)
![Desktop Label](https://raw.githubusercontent.com/patushie/dynamo_state_flow/main/assets/desktop_state_label.png)
![Mobile](https://raw.githubusercontent.com/patushie/dynamo_state_flow/main/assets/mobile_state_flow.png)
![Vertical](https://raw.githubusercontent.com/patushie/dynamo_state_flow/main/assets/veritcal_state_flow.png)

## 📄 License

This project is licensed under the Apache 2.0 License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/patushie/dynamo_state_flow/issues).