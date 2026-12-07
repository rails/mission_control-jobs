require "test_helper"

class MissionControl::Jobs::QueuesControllerTest < ActionDispatch::IntegrationTest
  test "redirect to queues index when queue doesn't exist" do
    get mission_control_jobs.application_queue_url(@application, "missing_queue")
    assert_redirected_to mission_control_jobs.application_queues_url(@application)
    follow_redirect!

    assert_select "article.is-danger", /Queue 'missing_queue' not found/
  end

  test "get queues" do
    job = DummyJob.perform_later(42)

    get mission_control_jobs.application_queues_url(@application)

    assert_select "p", "1 pending job across 1 queue"
    assert_select "thead th", "Queue"
    assert_select "thead th", "Pending jobs"

    assert_select "tbody tr", 1
    assert_select "tbody td", "default"
    assert_select "tbody td", "1"
  end

  test "truncate long job arguments in the queue's job list" do
    job = DummyJob.perform_later("a" * 1000)

    get mission_control_jobs.application_queue_url(@application, "default")
    assert_response :ok
    assert_select "tr.job", /a{297}\.\.\./
    assert_no_match(/a{298}/, response.body)

    get mission_control_jobs.application_job_url(@application, job.job_id)
    assert_response :ok
    assert_includes response.body, "a" * 1000
  end

  test "turbo prefetch is disabled" do
    get mission_control_jobs.application_queues_url(@application)

    assert_select %(meta[name="turbo-prefetch"][content="false"])
  end

  test "the departure board theme is off by default" do
    get mission_control_jobs.application_queues_url(@application)

    assert_select "body:not(.mc)"
    assert_select "header.mc-masthead", 0
    assert_select %(link[rel="stylesheet"][href*="mission_control/jobs/theme"]), 0
    assert_select %(link[rel="preload"][href*="DepartureMono"]), 0
    assert_no_match(/mission_control_jobs\.theme/, response.body)
  end

  test "the departure board theme is applied when configured" do
    previous_theme, MissionControl::Jobs.theme = MissionControl::Jobs.theme, :departure_board

    get mission_control_jobs.application_queues_url(@application)

    assert_select "body.mc"
    assert_select "header.mc-masthead button.mc-theme-toggle[data-controller=theme]"
    assert_select %(link[rel="stylesheet"][href*="mission_control/jobs/theme"])
    assert_select %(link[rel="preload"][as="font"][href*="DepartureMono-Regular"])
    assert_match(/mission_control_jobs\.theme/, response.body)
  ensure
    MissionControl::Jobs.theme = previous_theme
  end
end
