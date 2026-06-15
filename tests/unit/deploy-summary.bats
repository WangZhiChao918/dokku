#!/usr/bin/env bats

load test_helper

setup() {
  global_setup
  create_app
}

teardown() {
  destroy_app
  global_teardown
}

@test "(deploy-summary) default deploy omits summary" {
  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_not_contains "Deployment summary for"
}

@test "(deploy-summary) config enables summary fields" {
  run /bin/bash -c "dokku config:set --no-restart $TEST_APP DOKKU_DEPLOY_SUMMARY=1"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "Deployment summary for $TEST_APP"
  assert_output_contains "App URL:"
  assert_output_contains "Deploy source:"
  assert_output_contains "Builder type:"
  assert_output_contains "Image tag:"
  assert_output_contains "Proxy port:"
}

@test "(deploy-summary) --summary command switch prints fields" {
  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku deploy $TEST_APP --summary"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "Deployment summary for $TEST_APP"
  assert_output_contains "App URL:"
  assert_output_contains "Deploy source:"
  assert_output_contains "Builder type:"
  assert_output_contains "Image tag:"
  assert_output_contains "Proxy port:"
}
