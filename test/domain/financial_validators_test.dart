import 'package:cawis/domain/services/financial_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('amount must be positive', () {
    expect(() => FinancialValidators.amountPositive(0), throwsArgumentError);
    expect(() => FinancialValidators.amountPositive(-1), throwsArgumentError);
    expect(() => FinancialValidators.amountPositive(1), returnsNormally);
  });

  test('transfer rejects same account and non-positive amount', () {
    expect(
      () => FinancialValidators.transfer(
        sourceAccountId: 'a',
        destinationAccountId: 'a',
        amount: 100,
      ),
      throwsArgumentError,
    );
    expect(
      () => FinancialValidators.transfer(
        sourceAccountId: 'a',
        destinationAccountId: 'b',
        amount: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => FinancialValidators.transfer(
        sourceAccountId: 'a',
        destinationAccountId: 'b',
        amount: 100,
      ),
      returnsNormally,
    );
  });

  test('pocket withdraw cannot exceed balance', () {
    expect(
      () => FinancialValidators.pocketWithdraw(
        amount: 60000,
        currentBalance: 50000,
      ),
      throwsArgumentError,
    );
    expect(
      () => FinancialValidators.pocketWithdraw(
        amount: 50000,
        currentBalance: 50000,
      ),
      returnsNormally,
    );
  });

  test('budget rejects invalid amount and date range', () {
    expect(
      () => FinancialValidators.budget(
        amount: 0,
        startDate: DateTime.utc(2026, 1, 1),
        endDate: DateTime.utc(2026, 1, 31),
      ),
      throwsArgumentError,
    );
    expect(
      () => FinancialValidators.budget(
        amount: 100,
        startDate: DateTime.utc(2026, 2, 1),
        endDate: DateTime.utc(2026, 1, 31),
      ),
      throwsArgumentError,
    );
  });

  test('goal target must be positive', () {
    expect(() => FinancialValidators.goalTarget(0), throwsArgumentError);
    expect(() => FinancialValidators.goalTarget(1), returnsNormally);
  });
}
