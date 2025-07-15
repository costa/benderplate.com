class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  FRAMEWORK_PARAMS = %w[controller action format]

  class UnknownParameterError < StandardError; end
  class InvalidParameterError < StandardError; end

  rescue_from UnknownParameterError, with: :re_bad_request
  rescue_from InvalidParameterError, with: :re_bad_request
  rescue_from ActionView::MissingTemplate, with: :re_not_acceptable

  private

  # TODO? weak params?
  def no_more_params!
    unknown_params = params.keys - FRAMEWORK_PARAMS
    fail UnknownParameterError.new unknown_params  unless
      unknown_params.empty?
  end

  def re_bad_request
    head :bad_request
  end

  def re_not_acceptable
    head :not_acceptable
  end
end
