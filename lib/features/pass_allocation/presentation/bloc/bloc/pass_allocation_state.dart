sealed class PassAllocationState {
  const PassAllocationState();
}

class PassAllocationInitial extends PassAllocationState {
  const PassAllocationInitial();
}

class PassAllocationSubmitting extends PassAllocationState {
  const PassAllocationSubmitting();
}

class PassAllocationSubmitSuccess extends PassAllocationState {
  const PassAllocationSubmitSuccess(this.message);

  final String message;
}

class PassAllocationSubmitFailure extends PassAllocationState {
  const PassAllocationSubmitFailure(this.message);

  final String message;
}

class PassAllocationCheckoutSuccess extends PassAllocationState {
  const PassAllocationCheckoutSuccess(this.message);

  final String message;
}
