require "test_helper"

class MissionControl::Jobs::EngineTest < ActiveSupport::TestCase
  test "applies configured default_page_size" do
    assert_equal 50, ActiveJob::Base.default_page_size
    assert_equal 50, ActiveJob.jobs.default_page_size
  end

  test "offers live poll every 5 seconds by default" do
    assert_equal 5, MissionControl::Jobs.live_poll_interval.to_i
  end
end
