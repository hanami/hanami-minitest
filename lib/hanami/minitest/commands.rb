# frozen_string_literal: true

require "shellwords"

module Hanami
  module Minitest
    # @api private
    module Commands
      class Install < Hanami::CLI::Command
        def call
          append_gemfile
          append_gitignore
          copy_test_helper
          copy_support_minitest
          copy_support_db
          copy_support_features
          copy_support_operations
          copy_support_mailers
          copy_support_requests

          generate_request_test
        end

        private

        def append_gemfile
          gemfile_template = Hanami.bundled?("hanami-db") ? "gemfile_db" : "gemfile"

          append_unless_present(
            fs.expand_path("Gemfile"),
            fs.read(fs.expand_path(fs.join("generators", "templates", gemfile_template), __dir__))
          )
        end

        def append_gitignore
          append_unless_present(
            fs.expand_path(".gitignore"),
            fs.read(fs.expand_path(fs.join("generators", "templates", "gitignore"), __dir__))
          )
        end

        def append_unless_present(path, content)
          return if fs.exist?(path) && fs.read(path).include?(content)

          fs.append(path, content)
        end

        def copy_test_helper
          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "helper.rb"), __dir__),
            fs.join("test", "test_helper.rb")
          )
        end

        def copy_support_minitest
          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "support_minitest.rb"), __dir__),
            fs.join("test", "support", "minitest.rb")
          )
        end

        def copy_support_db
          return unless Hanami.bundled?("hanami-db")

          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "support_db.rb"), __dir__),
            fs.join("test", "support", "db.rb")
          )

          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "support_db_cleaning.rb"), __dir__),
            fs.join("test", "support", "db", "cleaning.rb")
          )
        end

        def copy_support_features
          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "support_features.rb"), __dir__),
            fs.join("test", "support", "features.rb")
          )
        end

        def copy_support_operations
          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "support_operations.rb"), __dir__),
            fs.join("test", "support", "operations.rb")
          )
        end

        def copy_support_mailers
          return unless Hanami.bundled?("hanami-mailer")

          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "support_mailers.rb"), __dir__),
            fs.join("test", "support", "mailers.rb")
          )
        end

        def copy_support_requests
          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "support_requests.rb"), __dir__),
            fs.join("test", "support", "requests.rb")
          )
        end

        def generate_request_test
          copy_unless_present(
            fs.expand_path(fs.join("generators", "templates", "request.rb"), __dir__),
            fs.join("test", "requests", "root_test.rb")
          )
        end

        def copy_unless_present(source, target)
          fs.create_or_skip(target, fs.read(source))
        end
      end

      module Generate
        class Slice < Hanami::CLI::Commands::App::Command
          def call(name:, force: false)
            slice = inflector.underscore(Shellwords.shellescape(name))

            generator = Generators::Slice.new(fs:, inflector:)
            generator.call(slice, force:)
          end
        end

        class Action < Hanami::CLI::Commands::App::Command
          def call(name:, slice: nil, skip_tests: false, force: false)
            return if skip_tests

            slice = inflector.underscore(Shellwords.shellescape(slice)) if slice
            key = inflector.underscore(Shellwords.shellescape(name))

            namespace = slice ? inflector.camelize(slice) : app.namespace
            base_path = slice ? "test/slices/#{slice}" : "test"

            generator = Generators::Action.new(fs:, inflector:)
            generator.call(key:, namespace:, base_path:, force:)
          end
        end

        class Part < Hanami::CLI::Commands::App::Command
          def call(name:, slice: nil, skip_tests: false, force: false)
            return if skip_tests

            slice = inflector.underscore(Shellwords.shellescape(slice)) if slice
            name = inflector.underscore(Shellwords.shellescape(name))

            generator = Generators::Part.new(fs:, inflector:)
            generator.call(app.namespace, slice, name, force:)
          end
        end

        class Operation < Hanami::CLI::Commands::App::Command
          def call(name:, slice: nil, skip_tests: false, force: false)
            return if skip_tests

            slice = inflector.underscore(Shellwords.shellescape(slice)) if slice
            key = inflector.underscore(Shellwords.shellescape(name))

            namespace = slice ? inflector.camelize(slice) : app.namespace
            base_path = slice ? "test/slices/#{slice}" : "test"

            generator = Generators::Operation.new(fs:, inflector:)
            generator.call(key:, namespace:, base_path:, force:)
          end
        end

        class Mailer < Hanami::CLI::Commands::App::Command
          def call(name:, slice: nil, skip_tests: false, force: false)
            return if skip_tests

            slice = inflector.underscore(Shellwords.shellescape(slice)) if slice
            key = inflector.underscore(Shellwords.shellescape(name))

            namespace = slice ? inflector.camelize(slice) : app.namespace
            base_path = slice ? "test/slices/#{slice}" : "test"

            generator = Generators::Mailer.new(fs:, inflector:)
            generator.call(key:, namespace:, base_path:, force:)
          end
        end
      end
    end
  end
end
