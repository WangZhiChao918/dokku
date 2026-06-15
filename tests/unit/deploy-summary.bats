#!/usr/bin/env bats

load test_helper

setup() {
  global_setup
  create_app
}

teardown() {
  rm -f "$DOKKU_ROOT/.dokkurc/DOKKU_DEPLOY_SUMMARY"
  destroy_app
  global_teardown
}

# ---------------------------------------------------------------------------
# deploy-summary:help
# ---------------------------------------------------------------------------
@test "(deploy-summary) help output includes deploy-summary" {
  run /bin/bash -c "dokku help"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "deploy-summary"
}

# ---------------------------------------------------------------------------
# Default behaviour: summary is NOT emitted during deploy
# ---------------------------------------------------------------------------
@test "(deploy-summary) summary not shown by default" {
  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_not_contains "Deploy summary"
}

# ---------------------------------------------------------------------------
# DOKKU_DEPLOY_SUMMARY=true: summary IS emitted during deploy
# ---------------------------------------------------------------------------
@test "(deploy-summary) summary shown when DOKKU_DEPLOY_SUMMARY=true" {
  echo "export DOKKU_DEPLOY_SUMMARY=true" > "$DOKKU_ROOT/.dokkurc/DOKKU_DEPLOY_SUMMARY"
  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "Deploy summary"
  assert_output_contains "App URL"
  assert_output_contains "Deploy source"
  assert_output_contains "Builder type"
  assert_output_contains "Image tag"
  assert_output_contains "Proxy type"
}

# ---------------------------------------------------------------------------
# dokku deploy-summary <app> command works after a deploy
# ---------------------------------------------------------------------------
@test "(deploy-summary) deploy-summary subcommand prints all fields" {
  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku deploy-summary $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "Deploy summary"
  assert_output_contains "App URL"
  assert_output_contains "Deploy source"
  assert_output_contains "Builder type"
  assert_output_contains "Image tag"
  assert_output_contains "Proxy type"
}

# ---------------------------------------------------------------------------
# dokku deploy-summary without app name fails gracefully
# ---------------------------------------------------------------------------
@test "(deploy-summary) deploy-summary without app fails" {
  run /bin/bash -c "dokku deploy-summary 2>&1 || true"
  echo "output: $output"
  echo "status: $status"
  assert_output_contains "Please specify an app to run the command on"
}

# ---------------------------------------------------------------------------
# dokku deploy-summary:help works
# ---------------------------------------------------------------------------
@test "(deploy-summary) deploy-summary:help" {
  run /bin/bash -c "dokku deploy-summary:help"
  echo "output: $output"
  echo "status: $status"
  assert_output_contains "deploy-summary"
}
