# Source this file from the Rails project root:
# source dev/aliases.zsh

_docker_rails_exec() {
  local service="${RAILS_DOCKER_SERVICE:-web}"

  if docker compose ps --status running "$service" | grep -q "$service"; then
    docker compose exec "$service" "$@"
  else
    docker compose run --rm "$service" "$@"
  fi
}

rails() {
  _docker_rails_exec bin/rails "$@"
}

rake() {
  _docker_rails_exec bin/rake "$@"
}

ruby() {
  _docker_rails_exec ruby "$@"
}

bundle() {
  _docker_rails_exec bundle "$@"
}

rubocop() {
  _docker_rails_exec bundle exec rubocop "$@"
}

rspec() {
  _docker_rails_exec bundle exec rspec "$@"
}

brakeman() {
  _docker_rails_exec bundle exec brakeman "$@"
}

console() {
  _docker_rails_exec bin/rails console "$@"
}

dbconsole() {
  _docker_rails_exec bin/rails dbconsole "$@"
}
