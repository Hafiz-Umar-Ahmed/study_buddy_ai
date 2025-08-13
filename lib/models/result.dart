class Result<T> {
  T? data;
  String? errorMessage;
  Result._({this.data, this.errorMessage});

  factory Result.success(T data) => Result._(data: data);
  factory Result.error(String errorMessage) =>
      Result._(errorMessage: errorMessage);
  bool get isSuccess => data != null;
}
