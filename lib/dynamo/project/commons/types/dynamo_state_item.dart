class DynamoStateItem {
  final String stateName;
  final int stateNumber;
  final bool currentState;

  DynamoStateItem({
    required this.stateName,
    required this.stateNumber,
    required this.currentState,
  });

  @override
  String toString() {
    return "{<stateName, $stateName>, <stateNumber, $stateNumber>, <currentState, $currentState>}";
  }
}