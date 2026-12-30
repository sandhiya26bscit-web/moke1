class RentalPropertyOption {
  const RentalPropertyOption({
    required this.id,
    required this.name,
    required this.locality,
    required this.distanceToTransit,
    required this.configuration,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.maintenanceFee,
    required this.estimatedUtilities,
    required this.facilities,
    this.isSelected = true,
  });

  final String id;
  final String name;
  final String locality;
  final String distanceToTransit;
  final String configuration;
  final double monthlyRent;
  final double securityDeposit;
  final double maintenanceFee;
  final double estimatedUtilities;
  final List<String> facilities;
  final bool isSelected;

  double get totalMonthlyExpense =>
      monthlyRent + maintenanceFee + estimatedUtilities;

  double get upfrontMoveInCost => monthlyRent + securityDeposit;

  RentalPropertyOption copyWith({bool? isSelected}) {
    return RentalPropertyOption(
      id: id,
      name: name,
      locality: locality,
      distanceToTransit: distanceToTransit,
      configuration: configuration,
      monthlyRent: monthlyRent,
      securityDeposit: securityDeposit,
      maintenanceFee: maintenanceFee,
      estimatedUtilities: estimatedUtilities,
      facilities: facilities,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

extension RentalPropertyListX on List<RentalPropertyOption> {
  List<RentalPropertyOption> get selectedProperties =>
      where((p) => p.isSelected).toList();

  RentalPropertyOption? get lowestMonthlyOutlay {
    final selected = selectedProperties;
    if (selected.isEmpty) return null;
    return selected.reduce(
      (best, curr) =>
          curr.totalMonthlyExpense < best.totalMonthlyExpense ? curr : best,
    );
  }

  RentalPropertyOption? get lowestDeposit {
    final selected = selectedProperties;
    if (selected.isEmpty) return null;
    return selected.reduce(
      (best, curr) => curr.securityDeposit < best.securityDeposit ? curr : best,
    );
  }

  RentalPropertyOption? get mostFacilities {
    final selected = selectedProperties;
    if (selected.isEmpty) return null;
    return selected.reduce(
      (best, curr) =>
          curr.facilities.length > best.facilities.length ? curr : best,
    );
  }
}
