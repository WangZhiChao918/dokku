#!/usr/bin/env bats

load test_helper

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

@test "(checks:report) info-flag works before deploy" {
  run /bin/bash -c "dokku checks:report $TEST_APP --checks-wait-to-retire"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:set $TEST_APP wait-to-retire 30"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-wait-to-retire"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "30"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-invalid-flag"
  echo "output: $output"
  echo "status: $status"
  assert_failure
  assert_output_contains "Invalid flag passed"
}

@test "(checks:report) --global --format json" {
  run /bin/bash -c "dokku checks:set --global wait-to-retire"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report --global --format json | jq -e ."
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report --global --format json | jq -r '.\"global-wait-to-retire\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output ""

  run /bin/bash -c "dokku checks:report --global --format json | jq -r '.\"computed-wait-to-retire\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "60"

  run /bin/bash -c "dokku checks:set --global wait-to-retire 90"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report --global --format json | jq -r '.\"global-wait-to-retire\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "90"

  run /bin/bash -c "dokku checks:report --global --format json | jq -r '.\"computed-wait-to-retire\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "90"

  run /bin/bash -c "dokku checks:report --global"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "global checks information"

  run /bin/bash -c "dokku checks:set --global wait-to-retire"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report --global --checks-global-wait-to-retire"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output ""

  run /bin/bash -c "dokku checks:report --global --checks-computed-wait-to-retire"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "60"
}

@test "(checks) checks:help" {
  run /bin/bash -c "dokku checks"
  echo "output: $output"
  echo "status: $status"
  assert_output_contains "Manage zero-downtime settings"
  help_output="$output"

  run /bin/bash -c "dokku checks:help"
  echo "output: $output"
  echo "status: $status"
  assert_output_contains "Manage zero-downtime settings"
  assert_output "$help_output"
}

@test "(checks) checks:disable" {
  run /bin/bash -c "dokku checks:disable $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "_all_"
}

@test "(checks) checks:disable -> checks:enable" {
  run /bin/bash -c "dokku checks:disable $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "_all_"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"

  run /bin/bash -c "dokku checks:enable $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"
}

@test "(checks) checks:disable -> checks:skip" {
  run /bin/bash -c "dokku checks:disable $TEST_APP web,worker,urgentworker,notifications"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "web,worker,urgentworker,notifications"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"

  run /bin/bash -c "dokku checks:skip $TEST_APP urgentworker,worker"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "urgentworker,worker"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "web,notifications"
}

@test "(checks) checks:skip" {
  run /bin/bash -c "dokku checks:skip $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "_all_"
}

@test "(checks) checks:skip -> checks:enable" {
  run /bin/bash -c "dokku checks:skip $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "_all_"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"

  run /bin/bash -c "dokku checks:enable $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"
}

@test "(checks) checks:skip -> checks:disable" {
  run /bin/bash -c "dokku checks:skip $TEST_APP web,worker,urgentworker,notifications"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "web,worker,urgentworker,notifications"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "none"

  run /bin/bash -c "dokku checks:disable $TEST_APP urgentworker,worker"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-disabled-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "urgentworker,worker"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-skipped-list"
  echo "output: $output"
  echo "status: $status"
  assert_output "web,notifications"
}

@test "(checks) checks:run" {
  run /bin/bash -c "dokku ps:scale $TEST_APP worker=1"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:run $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:run $TEST_APP web"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:run $TEST_APP web,worker"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:run $TEST_APP worker.1"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:run $TEST_APP web2"
  echo "output: $output"
  echo "status: $status"
  assert_failure

  run /bin/bash -c "dokku checks:run $TEST_APP web.2"
  echo "output: $output"
  echo "status: $status"
  assert_failure
}

@test "(checks) checks:disable -> app start with missing containers" {
  run /bin/bash -c "dokku ps:scale $TEST_APP worker=1"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:disable $TEST_APP worker"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku ps:stop $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku cleanup"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku ps:start $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success
}

@test "(checks) checks:templated" {
  run /bin/bash -c "dokku config:set $TEST_APP HEALTHCHECK_ENDPOINT=/healthcheck"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app nodejs-express dokku@$DOKKU_DOMAIN:$TEST_APP template_checks_file
  echo "output: $output"
  echo "status: $status"
  assert_output_contains "/healthcheck"
  assert_success
}

@test "(checks) listening checks" {
  if [[ "$TERM_PROGRAM" == "vscode" ]]; then
    skip "environment must be running in the host namespace"
  fi

  run /bin/bash -c "dokku config:set $TEST_APP ALT_PORT=5001"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_failure
  assert_output_contains "Failure in name='port listening check': container listening on expected IPv4 interface with an unexpected port: expected=5000 actual=5001"
  assert_output_contains "Running healthcheck name='port listening check' attempts=3 port=5000 retries=2 timeout=5 type='listening' wait=5"
}

@test "(checks) static-site defaults" {
  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-enabled"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "false"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-path"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "/"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-status"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "200"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-timeout"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "5"
}

@test "(checks) static-site set -> report" {
  run /bin/bash -c "dokku checks:set $TEST_APP static-site-enabled true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-path /health"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-status 204"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-timeout 8"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-enabled"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-path"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "/health"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-status"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "204"

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-timeout"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "8"
}

@test "(checks) static-site --format json" {
  run /bin/bash -c "dokku checks:set $TEST_APP static-site-enabled true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-path /assets/index.html"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --format json | jq -e ."
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --format json | jq -r '.\"static-site-enabled\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku checks:report $TEST_APP --format json | jq -r '.\"static-site-path\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "/assets/index.html"

  run /bin/bash -c "dokku checks:report $TEST_APP --format json | jq -r '.\"static-site-status\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "200"
}

@test "(checks) static-site enable -> disable" {
  run /bin/bash -c "dokku checks:set $TEST_APP static-site-enabled true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-enabled"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-enabled false"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-enabled"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "false"

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-path /foo"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-path"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-path"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "/"

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-enabled"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku checks:report $TEST_APP --checks-static-site-enabled"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "false"
}

@test "(checks) static-site validation" {
  run /bin/bash -c "dokku checks:set $TEST_APP static-site-enabled maybe"
  echo "output: $output"
  echo "status: $status"
  assert_failure
  assert_output_contains "must be 'true' or 'false'"

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-path health"
  echo "output: $output"
  echo "status: $status"
  assert_failure
  assert_output_contains "must start with '/'"

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-status 9999"
  echo "output: $output"
  echo "status: $status"
  assert_failure
  assert_output_contains "between 100 and 599"

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-status abc"
  echo "output: $output"
  echo "status: $status"
  assert_failure

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-timeout 0"
  echo "output: $output"
  echo "status: $status"
  assert_failure
  assert_output_contains "positive integer"

  run /bin/bash -c "dokku checks:set $TEST_APP static-site-timeout abc"
  echo "output: $output"
  echo "status: $status"
  assert_failure

  run /bin/bash -c "dokku checks:set --global static-site-enabled true"
  echo "output: $output"
  echo "status: $status"
  assert_failure
  assert_output_contains "per-app only"
}
