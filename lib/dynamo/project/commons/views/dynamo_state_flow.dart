import 'package:dynamo_state_flow/dynamo/project/commons/system/entities/log_level.dart';
import 'package:dynamo_state_flow/dynamo/project/commons/system/handlers/app_logger.dart';
import 'package:dynamo_state_flow/dynamo/project/commons/system/handlers/dynamo_commons.dart';
import 'package:flutter/material.dart';

import '../types/dynamo_state_item.dart';

class DynamoStateFlow extends StatefulWidget {
  final int visibleCount;
  final bool isHorizontal;
  final Color? lightBackground;
  final Color? lightForeground;
  final Color? darkBackground;
  final Color? darkForeground;
  final double borderRadius;
  final double lineThickness;
  final double spacing;
  final bool? showLabelMode;
  final Color? stateNameColor;
  //
  final int? allSteps;
  final int? index;
  final Function(int)? findActionStepBySystemStepNo;

  const DynamoStateFlow({
    super.key,
    this.visibleCount = 4,
    this.isHorizontal = true,
    this.lightBackground,
    this.lightForeground,
    this.darkBackground,
    this.darkForeground,
    this.borderRadius = 12.0,
    this.lineThickness = 2.0,
    this.spacing = 16.0,
    this.showLabelMode = false,
    this.stateNameColor = Colors.indigo,
    this.allSteps,
    this.index,
    this.findActionStepBySystemStepNo,
  });

  @override
  State<DynamoStateFlow> createState() => _DynamoStateFlowState();
}

class _DynamoStateFlowState extends State<DynamoStateFlow> {
  late ScrollController _scrollController;
  late List<DynamoStateItem> _visibleStates;
  late int _currentIndex;
  List<DynamoStateItem> workflowStateList = <DynamoStateItem>[];
  //
  AppLogger logger = AppLogger.getInstance();

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  @override
  void didUpdateWidget(DynamoStateFlow old) {
    super.didUpdateWidget(old);
    final newCurrent = workflowStateList.indexWhere((s) => s.currentState);
    if (newCurrent != _currentIndex) {
      setState(() {
        _currentIndex = newCurrent;
        _visibleStates = _getVisibleStates();
      });
      _scrollToCurrent();
    }
  }

  List<DynamoStateItem> _getVisibleStates() {
    if (workflowStateList.length <= widget.visibleCount) return workflowStateList;
    int start = (_currentIndex - (widget.visibleCount ~/ 2)).clamp(0, workflowStateList.length - widget.visibleCount);
    return workflowStateList.sublist(start, start + widget.visibleCount);
  }

  void _scrollToCurrent() {
    if (!_scrollController.hasClients) return;
    final indexInVisible = _visibleStates.indexWhere((s) => s.currentState);
    if (indexInVisible == -1) return;

    final double itemWidth = 100.0 + widget.spacing;
    final double itemHeight = 80.0 + widget.spacing;

    final double offset = widget.isHorizontal
        ? indexInVisible * itemWidth - _scrollController.position.viewportDimension / 2 + itemWidth / 2
        : indexInVisible * itemHeight - _scrollController.position.viewportDimension / 2 + itemHeight / 2;

    _scrollController.animateTo(
      offset.clamp(0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  Color _bg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? (widget.darkBackground ?? Colors.grey[900]!) : (widget.lightBackground ?? Colors.blue);

  Color _fg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? (widget.darkForeground ?? Colors.white) : (widget.lightForeground ?? Colors.white);

  @override
  Widget build(BuildContext context) {
    workflowStateList = buildWorkflowStates(
      widget.allSteps!,
      widget.index!,
      widget.findActionStepBySystemStepNo,
      showStateLabel: widget.showLabelMode!,
    );

    _currentIndex = workflowStateList.indexWhere((s) => s.currentState);
    _visibleStates = _getVisibleStates();

    final isMobile = DynamoCommons.isMobile(context);
    final currentState = _currentIndex != -1 ? workflowStateList[_currentIndex] : null;

    final flow = widget.isHorizontal ? _buildHorizontalFlow(isMobile) : _buildVerticalFlow(isMobile);

    if ((isMobile && currentState != null) || (!widget.showLabelMode!)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          flow,
          SizedBox(
            height: 12,
          ),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _fg(context),
            ),
            child: Text(
              currentState != null ? currentState.stateName : "",
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 17.0,
                fontWeight: FontWeight.bold,
                color: widget.stateNameColor,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }

    return flow;
  }

  Widget _buildHorizontalFlow(bool isMobile) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _buildNodes(isMobile),
      ),
    );
  }

  Widget _buildVerticalFlow(bool isMobile) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _buildNodes(isMobile),
      ),
    );
  }

  List<Widget> _buildNodes(bool isMobile) {
    final List<Widget> nodes = [];
    final bg = _bg(context);
    final fg = _fg(context);

    for (int i = 0; i < _visibleStates.length; i++) {
      final state = _visibleStates[i];
      final globalIdx = workflowStateList.indexOf(state);
      final isFirst = globalIdx == 0;
      final isLast = globalIdx == workflowStateList.length - 1;
      final isCurrent = state.currentState;

      if (i > 0) {
        nodes.add(
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: widget.isHorizontal ? widget.spacing : widget.lineThickness,
            height: widget.isHorizontal ? widget.lineThickness : widget.spacing,
            color: fg.withValues(alpha: 0.5),
          ),
        );
      }

      nodes.add(
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          child: _buildStateBox(
            state: state,
            isFirst: isFirst,
            isLast: isLast,
            isCurrent: isCurrent,
            showLabel: !isMobile && widget.showLabelMode!,
            bg: bg,
            fg: fg,
          ),
        ),
      );
    }

    return nodes;
  }

  List<DynamoStateItem> buildWorkflowStates(
    int allSteps,
    int index,
    Function(int)? findActionStepBySystemStepNo, {
    bool showStateLabel = false,
  }) {
    int stepIndex = 1;
    int indexDelta = 0;
    List<DynamoStateItem> stateItemList = <DynamoStateItem>[];

    if (widget.visibleCount > allSteps) {
      logger.log(
        "++++++++++++++++++++++++++ [visibleCount] (${widget.visibleCount}) cannot be greater than [allSteps] ($allSteps)",
        logLevel: LogLevel.error,
      );

      return stateItemList;
    }

    int visibleItems = 0;
    if (widget.visibleCount > 0) {
      visibleItems = widget.visibleCount;
    } else {
      visibleItems = DynamoCommons.isMobile(context) ? 4 : 6;
    }

    int currentIndex = recalibrateTo4Point(index, 0, visibleItems);

    if ((index > visibleItems) && (allSteps > visibleItems)) {
      indexDelta = calculateStartingIndex(index, visibleItems);
      stepIndex = stepIndex + indexDelta;

      currentIndex = index;
    }

    for (int i = stepIndex; i <= (visibleItems + indexDelta); i++) {
      if ((allSteps >= visibleItems) && (i <= allSteps)) {
        DynamoStateItem stateItem = DynamoStateItem(
            stateName: findActionStepBySystemStepNo!(
              i,
            ),
            stateNumber: i,
            currentState: currentIndex == i ? true : false);

        stateItemList.add(stateItem);
      }
    }

    return stateItemList;
  }

  int calculateStartingIndex(int index, int visibleItems) {
    int startingIndex = 0;

    if (index > visibleItems) {
      startingIndex = index - visibleItems;
    }

    return startingIndex;
  }

  int recalibrateTo4Point(int pointValue, int depth, int indexPoint) {
    int step4Val = 0;

    if (pointValue > indexPoint) {
      step4Val = recalibrateTo4Point(pointValue - indexPoint, ++depth, indexPoint);
    } else {
      if (depth == 0) {
        step4Val = pointValue;
      } else {
        step4Val = indexPoint;
      }
    }

    return step4Val;
  }

  Widget _buildStateBox({
    required DynamoStateItem state,
    required bool isFirst,
    required bool isLast,
    required bool isCurrent,
    required bool showLabel,
    required Color bg,
    required Color fg,
    VoidCallback? onTap,
  }) {
    final isEndpoint = isFirst || isLast;
    final radius = isEndpoint ? 50.0 : widget.borderRadius;
    final isMobile = MediaQuery.of(context).size.width < 600 || !widget.showLabelMode!;

    Widget child = Card(
      elevation: isCurrent ? 24.0 : 18.0,
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: isCurrent ? BorderSide(color: fg, width: 3.0) : BorderSide.none,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: isCurrent
            ? BoxDecoration(
                border: Border.all(color: fg.withValues(alpha: 0.6), width: 2),
                borderRadius: BorderRadius.circular(radius),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${state.stateNumber}',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: fg),
            ),
            if (showLabel) ...[
              const SizedBox(height: 4),
              Text(
                state.stateName,
                style: TextStyle(
                  fontSize: 12,
                  color: fg,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap != null || isMobile) {
      child = Tooltip(
        message: isMobile ? state.stateName : null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: child,
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 80),
      child: child,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
