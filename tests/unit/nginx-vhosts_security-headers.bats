#!/usr/bin/env bats

load test_helper

setup() {
  global_setup
  [[ -f "$DOKKU_ROOT/VHOST" ]] && cp -fp "$DOKKU_ROOT/VHOST" "$DOKKU_ROOT/VHOST.bak"
  create_app
}

teardown() {
  destroy_app
  [[ -f "$DOKKU_ROOT/VHOST.bak" ]] && mv "$DOKKU_ROOT/VHOST.bak" "$DOKKU_ROOT/VHOST" && chown dokku:dokku "$DOKKU_ROOT/VHOST"
  global_teardown
}

@test "(nginx:security-headers) nginx:set security-headers validation" {
  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers false"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "false"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-computed-security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "false"
}

@test "(nginx:security-headers) nginx:set security-headers-custom validation" {
  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers-custom /etc/nginx/custom-security.conf.sigil"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-security-headers-custom"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "/etc/nginx/custom-security.conf.sigil"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers-custom"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-security-headers-custom"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output ""
}

@test "(nginx:security-headers) global security-headers property" {
  run /bin/bash -c "dokku nginx:set --global security-headers true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-global-security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-computed-security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers false"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --nginx-computed-security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "false"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:set --global security-headers"
  echo "output: $output"
  echo "status: $status"
  assert_success
}

@test "(nginx:security-headers) report includes security-headers in json" {
  run create_app
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"security-headers\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"computed-security-headers\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "true"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers-custom /custom/path.sigil"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"security-headers-custom\"'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output "/custom/path.sigil"
}

@test "(nginx:security-headers) security-headers property set/get cycle" {
  assert_nginx_property_set_get() {
    declare prop="$1" app_value="$2" global_value="$3"

    run /bin/bash -c "dokku nginx:set --global $prop"
    assert_success

    run /bin/bash -c "dokku nginx:set --global $prop '$global_value'"
    assert_success

    run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"global-$prop\"'"
    assert_success
    assert_output "$global_value"

    run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"computed-$prop\"'"
    assert_success
    assert_output "$global_value"

    run /bin/bash -c "dokku nginx:set $TEST_APP $prop '$app_value'"
    assert_success

    run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"$prop\"'"
    assert_success
    assert_output "$app_value"

    run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"computed-$prop\"'"
    assert_success
    assert_output "$app_value"

    run /bin/bash -c "dokku nginx:set $TEST_APP $prop"
    assert_success

    run /bin/bash -c "dokku nginx:set --global $prop"
    assert_success

    run /bin/bash -c "dokku nginx:report $TEST_APP --format json | jq -r '.\"global-$prop\"'"
    assert_success
    assert_output ""
  }

  assert_nginx_property_set_get "security-headers" "true" "false"
  assert_nginx_property_set_get "security-headers-custom" "/app/custom.sigil" "/global/custom.sigil"
}

@test "(nginx:security-headers) deploy with security-headers enabled" {
  local SECURITY_CONF="/home/dokku/${TEST_APP}/nginx.conf.d/security-headers.conf"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "Enabling security headers"

  run /bin/bash -c "test -f $SECURITY_CONF"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "cat $SECURITY_CONF | grep 'X-Frame-Options'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "SAMEORIGIN"

  run /bin/bash -c "cat $SECURITY_CONF | grep 'X-Content-Type-Options'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "nosniff"

  run /bin/bash -c "cat $SECURITY_CONF | grep 'Referrer-Policy'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "strict-origin-when-cross-origin"

  run /bin/bash -c "cat $SECURITY_CONF | grep 'X-XSS-Protection'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "1; mode=block"
}

@test "(nginx:security-headers) deploy with security-headers disabled" {
  local SECURITY_CONF="/home/dokku/${TEST_APP}/nginx.conf.d/security-headers.conf"

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers false"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "test -f $SECURITY_CONF"
  echo "output: $output"
  echo "status: $status"
  assert_failure
}

@test "(nginx:security-headers) deploy with custom security-headers template" {
  local SECURITY_CONF="/home/dokku/${TEST_APP}/nginx.conf.d/security-headers.conf"
  local CUSTOM_TEMPLATE="/home/dokku/${TEST_APP}/custom-security.conf.sigil"

  run /bin/bash -c "echo 'add_header X-Custom-Security \"custom-value\" always;' > $CUSTOM_TEMPLATE"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "chown dokku:dokku $CUSTOM_TEMPLATE"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers-custom $CUSTOM_TEMPLATE"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "user-supplied"

  run /bin/bash -c "test -f $SECURITY_CONF"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "cat $SECURITY_CONF | grep 'X-Custom-Security'"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "custom-value"
}

@test "(nginx:security-headers) toggle security-headers after deploy" {
  local SECURITY_CONF="/home/dokku/${TEST_APP}/nginx.conf.d/security-headers.conf"

  run deploy_app
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "test -f $SECURITY_CONF"
  echo "output: $output"
  echo "status: $status"
  assert_failure

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers true"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku proxy:build-config $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success
  assert_output_contains "Enabling security headers"

  run /bin/bash -c "test -f $SECURITY_CONF"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku nginx:set $TEST_APP security-headers false"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "dokku proxy:build-config $TEST_APP"
  echo "output: $output"
  echo "status: $status"
  assert_success

  run /bin/bash -c "test -f $SECURITY_CONF"
  echo "output: $output"
  echo "status: $status"
  assert_failure
}
