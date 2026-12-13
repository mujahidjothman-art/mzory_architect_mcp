# frozen_string_literal: true

require_relative 'test_helper'
require 'json'

# Every ```json example in skills/*/SKILL.md that calls a builder or a
# calculator must run in the mock with exactly the parameters shown (no unknown
# names, valid enums, valid geometry). Keeps the skills honest as builders evolve.
#
# A block may hold several JSON objects one after another (one per step), and an
# example may leave out "tool": the kind is then taken from its "builder" or
# "calculator" key. Text in a block that is not valid JSON fails the test, so no
# example is skipped without anyone noticing.
class TestSkillExamples < Minitest::Test
  include MockHelpers

  ROOT = File.expand_path('../..', __dir__)

  # Splits a block into its top-level {...} objects (braces inside strings are
  # ignored). Returns [[source, parsed or nil], ...].
  def self.json_objects(src)
    out = []
    depth = 0
    start = nil
    in_str = false
    esc = false
    src.each_char.with_index do |ch, i|
      if in_str
        if esc
          esc = false
        elsif ch == '\\'
          esc = true
        elsif ch == '"'
          in_str = false
        end
        next
      end
      case ch
      when '"' then in_str = true
      when '{'
        start = i if depth.zero?
        depth += 1
      when '}'
        depth -= 1
        if depth.zero? && start
          out << src[start..i]
          start = nil
        end
      end
    end
    out << src[start..-1] if start # unclosed object
    out.map do |s|
      begin
        [s, JSON.parse(s)]
      rescue JSON::ParserError
        [s, nil]
      end
    end
  end

  def self.kind_of(data)
    return nil unless data.is_a?(Hash)
    return data['tool'] if %w[build calculate].include?(data['tool'])
    return 'build' if data['builder'] && !data.key?('tool')
    return 'calculate' if data['calculator'] && !data.key?('tool')

    nil
  end

  BLOCKS = Dir[File.join(ROOT, 'skills', '*', 'SKILL.md')].sort.flat_map do |path|
    skill = File.basename(File.dirname(path))
    File.read(path, encoding: 'UTF-8').scan(/```json\s*\n(.*?)```/m).flatten.each_with_index.map do |src, i|
      [skill, i, src]
    end
  end

  EXAMPLES = []
  INVALID = []
  BLOCKS.each do |skill, i, src|
    json_objects(src).each_with_index do |(text, data), j|
      if data.nil?
        INVALID << "#{skill} block #{i}: #{text[0, 80].tr("\n", ' ')}"
        next
      end
      kind = kind_of(data)
      EXAMPLES << [skill, "#{i}_#{j}", kind, data] if kind
    end
  end

  EXAMPLES.each do |skill, id, kind, data|
    define_method("test_#{skill.tr('-', '_')}_example_#{id}") do
      fresh_model
      if kind == 'build'
        r = build(data['builder'], data['params'] || {})
        refute_nil r[:created], "#{skill} example #{id} (#{data['builder']}) returned nothing"
      else
        r = calc(data['calculator'], data['params'] || {})
        refute_nil r[:result], "#{skill} example #{id} (#{data['calculator']}) returned no result"
      end
    end
  end

  def test_examples_found
    assert EXAMPLES.size >= 170, "expected about 172 skill examples, found #{EXAMPLES.size}"
  end

  def test_every_json_block_parses
    assert_empty INVALID, "invalid JSON in skill examples:\n#{INVALID.join("\n")}"
  end
end
