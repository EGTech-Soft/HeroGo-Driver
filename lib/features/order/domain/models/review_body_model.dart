class ReviewBodyModel {
  int? orderId;
  int? rating;
  int? userId;
  String? comment;
  String? token;

  ReviewBodyModel({
    this.orderId,
    this.rating,
    this.userId,
    this.comment,
    this.token,
  });

  ReviewBodyModel.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    rating = json['rating'];
    userId = json['user_id'];
    comment = json['comment'];
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order_id'] = orderId;
    data['rating'] = rating;
    data['user_id'] = userId;
    data['comment'] = comment;
    data['token'] = token;
    return data;
  }
}
