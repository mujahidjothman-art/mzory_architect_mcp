# frozen_string_literal: true

require_relative 'test_helper'

# Smoke test: EVERY registered builder must run with its default parameters
# (plus any listed in SAMPLE for required ones) and produce valid output inside
# a committed undo operation. Every calculator must run with defaults too.
class TestAllBuilders < Minitest::Test
  include MockHelpers

  SAMPLE = {
    'extrude_polygon' => { 'points' => [[0, 0], [4000, 0], [4000, 3000], [0, 3000]] },
    'text_label' => { 'text' => 'Living room' }
  }.freeze

  MzoryArchitect::BUILDERS.names.each do |name|
    define_method("test_builder_#{name}") do
      fresh_model
      entry = MzoryArchitect::BUILDERS.fetch(name)
      params = SAMPLE.fetch(name, {})
      params = entry.params.each_with_object(params.dup) do |(k, s), h|
        h[k.to_s] = s[:example] if s[:required] && s.key?(:example) && !h.key?(k.to_s)
      end
      r = build(name, params)
      assert_equal :committed, Sketchup.active_model.operations.last[1], "#{name} did not commit"
      refute_nil r[:created], "#{name} returned no created list"
      next if r[:data] && r[:created].empty? # data-only builders (setup)

      refute_empty r[:created], "#{name} created nothing"
      r[:created].each do |c|
        next unless c[:bounds_mm]

        assert c[:bounds_mm][:size].all? { |s| s.finite? }, "#{name}: bad bounds"
      end
    end
  end

  MzoryArchitect::CALCULATORS.names.each do |name|
    define_method("test_calculator_#{name}") do
      entry = MzoryArchitect::CALCULATORS.fetch(name)
      params = entry.params.each_with_object({}) do |(k, s), h|
        h[k.to_s] = s[:example] if s[:required] && s.key?(:example)
      end
      r = MzoryArchitect::CALCULATORS.invoke(name, params)
      assert_kind_of Hash, r, "#{name} must return a Hash"
    end
  end

  def test_every_builder_documents_itself
    MzoryArchitect::BUILDERS.each_entry do |e|
      assert e.description.to_s.size > 20, "#{e.name}: description too short"
      e.params.each do |k, s|
        next unless s[:required]

        assert(s.key?(:example) || SAMPLE.key?(e.name), "#{e.name}.#{k} is required but has no :example")
      end
    end
  end
end
