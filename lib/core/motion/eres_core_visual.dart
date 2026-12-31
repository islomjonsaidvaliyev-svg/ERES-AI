import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

/// Runtime states expected by the ERES Core Rive state machine.
enum EresCoreState {
  idle,
  listening,
  thinking,
  working,
  success,
  error,
  paused,
}

/// Displays the authored ERES Core Rive asset when it is available.
///
/// The Rive file must expose a default View Model with a String property
/// named `state`. Its State Machine should react to the values represented
/// by [EresCoreState]. Until the authored file is added, [fallback] is used.
class EresCoreVisual extends StatefulWidget {
  const EresCoreVisual({
    super.key,
    required this.fallback,
    this.state = EresCoreState.idle,
    this.width = 270,
    this.height = 270,
  });

  final Widget fallback;
  final EresCoreState state;
  final double width;
  final double height;

  static const assetPath = 'assets/animations/rive/eres_core.riv';

  @override
  State<EresCoreVisual> createState() => _EresCoreVisualState();
}

class _EresCoreVisualState extends State<EresCoreVisual> {
  late final rive.FileLoader _fileLoader = rive.FileLoader.fromAsset(
    EresCoreVisual.assetPath,
    riveFactory: rive.Factory.rive,
  );

  rive.ViewModelInstance? _viewModelInstance;
  rive.ViewModelInstanceString? _stateProperty;

  rive.RiveWidgetController _createController(rive.File file) {
    final controller = rive.RiveWidgetController(file);
    _viewModelInstance?.dispose();
    _viewModelInstance = controller.dataBind(rive.DataBind.auto());
    _stateProperty = _viewModelInstance?.string('state');
    _stateProperty?.value = widget.state.name;
    return controller;
  }

  @override
  void didUpdateWidget(covariant EresCoreVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _stateProperty?.value = widget.state.name;
    }
  }

  @override
  void dispose() {
    _viewModelInstance?.dispose();
    _fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final visual = reduceMotion
        ? widget.fallback
        : rive.RiveWidgetBuilder(
            fileLoader: _fileLoader,
            controller: _createController,
            builder: (context, state) => switch (state) {
              rive.RiveLoading() => widget.fallback,
              rive.RiveFailed() => widget.fallback,
              rive.RiveLoaded() => rive.RiveWidget(
                  controller: state.controller,
                  fit: rive.Fit.contain,
                ),
            },
          );

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'ERES Core: ${widget.state.name}',
      liveRegion: true,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: visual,
      ),
    );
  }
}
