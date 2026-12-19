# frozen_string_literal: true

require_relative 'test_helper'

# The bridge to other extensions, tested with a small pretend extension (nothing of a real one is used here).
class TestPluginHost < Minitest::Test
  include MockHelpers

  HOST = MzoryArchitect::PluginHost
  Cmd = Struct.new(:menu_text, :tooltip, :proc)

  def setup
    fresh_model
    @log = { inputs: [], messages: [], blocked: [] }
  end

  def answer(answers = nil, confirm: true, &blk)
    HOST.answering(answers, confirm, false, @log, &blk)
  end

  def test_every_command_is_answered_by_the_dispatcher
    %w[list_plugins plugin_commands plugin_run plugin_build].each { |c| assert_includes MzoryArchitect::Dispatcher::COMMANDS, c }
  end

  def test_input_box_gets_defaults_named_answers_and_the_right_types
    labels = ['Diameter: ', 'Sides: ', 'Group: ', 'Layer: ']
    defaults = [2.0.to_l, 12, 'Yes', 'Layer0']
    lists = ['', '', 'Yes|No', '']
    assert_equal defaults, answer { UI.inputbox(labels, defaults, lists, 'Pipe') }
    r = answer({ 'diameter' => 50.8, 'sides' => '24', 'group' => false }) { UI.inputbox(labels, defaults, lists, 'Pipe') }
    assert_in_delta 2.0, r[0].to_f, 1e-6, 'millimetres become inches'
    assert_equal [24, 'No', 'Layer0'], r[1..-1]
    given = 0.5.to_l
    assert(answer([given]) { UI.inputbox(['Diameter'], [4.0]) }[0].equal?(given), 'a length stays a length even when the default is a plain number')
    assert_equal [10, 12], answer([nil, 12]) { UI.inputbox(%w[A B], [10, 3]) }
    assert_equal ['Yes', 'No'], @log[:inputs].first[:fields][2][:options]
  end

  def test_wrong_answers_say_what_is_allowed
    e = assert_raises(ArgumentError) { answer({ 'colour' => 1 }) { UI.inputbox(['Width'], [1.0]) } }
    assert_match(/Fields: Width/, e.message)
    e = assert_raises(ArgumentError) { answer({ 'kind' => 'Blue' }) { UI.inputbox(['Kind'], ['Red'], ['Red|Green']) } }
    assert_match(/Red \| Green/, e.message)
  end

  def test_asking_cancels_the_box_and_windows_never_stop_sketchup
    assert_equal false, answer(:ask) { UI.inputbox(['Width'], [1.0]) }
    assert_equal IDYES, answer { UI.messagebox('Go on?', MB_YESNO) }
    assert_equal IDNO, answer(confirm: false) { UI.messagebox('Go on?', MB_YESNO) }
    answer { UI.openURL('https://example.com') }
    assert_equal ['Go on?', 'Go on?'], @log[:messages]
    assert_match(/openURL/, @log[:blocked].first)
  end

  def test_the_real_windows_come_back_even_after_an_error
    before = UI.method(:messagebox).source_location
    assert_raises(RuntimeError) { answer { raise 'boom' } }
    refute_nil before
    UI.messagebox('after')
    assert_empty @log[:messages]
  end

  def test_licence_update_and_uninstall_commands_are_refused
    ['Activate licence', 'License...', 'Check for updates', 'Uninstall', 'Purge all data', 'Visit web site', 'About X'].each do |t|
      assert_match HOST::DENY, t
    end
    ['Loft by Spline', 'Pipe Along Path [TIG]', 'Subdivide and Smooth', 'Make Unique', 'Round'].each { |t| refute t =~ HOST::DENY, t }
  end

  def test_folder_names
    assert_equal 'tt_truebend', HOST.folder_of('C:/x/SketchUp/Plugins/tt_truebend/command.rb')
    assert_equal 'Weld', HOST.folder_of('C:\\x\\Plugins\\Weld.rb')
  end

  def test_a_missing_extension_is_named
    e = assert_raises(MzoryArchitect::PluginRecipes::PluginMissing) { build_with('loft', 'sections' => [{}, {}]) }
    assert_match(/Curviloft/, e.message)
    assert_raises(ArgumentError) { build_with('nothing', {}) }
    assert(MzoryArchitect::PluginRecipes.list.none? { |r| r[:ready] })
  end

  def build_with(recipe, params)
    MzoryArchitect::Dispatcher.handle('command' => 'plugin_build', 'params' => { 'recipe' => recipe, 'params' => params })
  end
end
