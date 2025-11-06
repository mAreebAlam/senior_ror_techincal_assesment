# frozen_string_literal: true

class BaseService
  attr_reader :result

  def self.call(*args, **kwargs)
    new(*args, **kwargs).call
  end

  def initialize(*args, **kwargs)
    @result = ServiceResult.new
  end

  def call
    execute
    result
  rescue StandardError => e
    result.add_error(e.message)
    result
  end

  private

  def execute
    raise NotImplementedError, 'Subclasses must implement #execute'
  end

  def success!(data = nil)
    result.success = true
    result.data = data
  end

  def failure!(errors)
    result.success = false
    result.errors = Array(errors)
  end
end

# Service result object
class ServiceResult
  attr_accessor :success, :data, :errors

  def initialize
    @success = false
    @data = nil
    @errors = []
  end

  def success?
    success
  end

  def failure?
    !success
  end

  def add_error(error)
    errors << error
  end
end

