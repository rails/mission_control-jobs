require_relative "../application_system_test_case"

class LivePollTest < ApplicationSystemTestCase
  setup do
    @original_live_poll_interval = MissionControl::Jobs.live_poll_interval
    MissionControl::Jobs.live_poll_interval = 0.2
  end

  teardown do
    MissionControl::Jobs.live_poll_interval = @original_live_poll_interval
  end

  test "refresh the page when enabled" do
    create_queues *10.times.collect { |index| "queue_#{index}" }
    visit queues_path

    click_on "Live poll"
    create_queues "queue_10"

    assert_text "11 pending jobs across 11 queues"
    assert_selector "[data-poll-target=toggle] button[aria-pressed=true].is-success"
  end

  test "keep live poll enabled across pages" do
    create_queues "queue_1"
    visit queues_path

    click_on "Live poll"
    click_on "queue_1"

    assert_selector "[data-poll-target=toggle] [aria-pressed=true]"
  end

  test "don't refresh the page by default" do
    create_queues *10.times.collect { |index| "queue_#{index}" }
    visit queues_path

    create_queues "queue_10"
    sleep 1

    assert_text "10 pending jobs across 10 queues"
  end

  test "keep the text typed in a filter while refreshing" do
    2.times { |index| FailingJob.set(queue: "queue_1").perform_later("failing-arg-#{index}") }
    perform_enqueued_jobs
    visit jobs_path(:failed)

    click_on "Live poll"
    fill_in "filter[job_class_name]", with: "Fail"

    FailingJob.set(queue: "queue_1").perform_later("failing-arg-new")
    perform_enqueued_jobs

    assert_text "failing-arg-new"
    assert_field "filter[job_class_name]", with: "Fail", focused: true
  end

  test "don't offer live poll in job pages" do
    create_queues "queue_1"
    visit queues_path

    click_on "queue_1"
    click_on "DynamicQueueJob"

    assert_no_selector "[data-controller~='poll']"
    assert_no_button "Live poll"
  end

  test "keep flash messages while refreshing" do
    FailingJob.set(queue: "queue_1").perform_later("failing-arg-0")
    perform_enqueued_jobs
    visit jobs_path(:failed)

    click_on "Live poll"
    within_job_row "failing-arg-0" do
      click_on "Retry"
    end
    sleep 1

    assert_text "Retried job with id"
    assert_selector "[data-poll-target=toggle] button[aria-pressed=true].is-success"
  end
end
