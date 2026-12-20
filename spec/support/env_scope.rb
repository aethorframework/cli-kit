# frozen_string_literal: true

# Temporarily overrides environment variables and restores the originals.
class EnvScope
  def initialize(env = ENV)
    @env = env
  end

  def value(key)
    @env.fetch(key)
  end

  def with(overrides)
    previous = overrides.to_h { |key, _| [key, @env.fetch(key, nil)] }
    assign(overrides)
    yield
  ensure
    assign(previous)
  end

  private

  def assign(values)
    values.each do |key, value|
      next @env.delete(key) unless value

      @env[key] = value
    end
  end
end
