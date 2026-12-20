# frozen_string_literal: true

require "test_helper"

class Hanami::Minitest::Commands::Generate::SliceTest < ::Minitest::Test
  def setup
    @stdout = StringIO.new
    @fs = Hanami::CLI::Files.new(stdout: @stdout)
    @subject = Hanami::Minitest::Commands::Generate::Slice.new(fs: @fs)
  end

  def test_generates_action_test_file
    within_application_directory do
      @subject.call(name: "main")

      action_test = <<~EXPECTED
        # frozen_string_literal: true

        require "test_helper"

        module Main
          class ActionTest < Hanami::Minitest::Test
            test "pending" do
              skip "Add tests for Main actions"
            end
          end
        end
      EXPECTED

      assert_equal action_test, @fs.read("test/slices/main/action_test.rb")
      assert_includes @stdout.string, "create  test/slices/main/action_test.rb"
    end
  end

  def test_generates_actions_keep_file
    within_application_directory do
      @subject.call(name: "main")

      assert_equal "", @fs.read("test/slices/main/actions/.keep")
    end
  end

  def test_generates_files_for_snake_case_slice_name
    within_application_directory do
      @subject.call(name: "my_slice")

      action_test = <<~EXPECTED
        # frozen_string_literal: true

        require "test_helper"

        module MySlice
          class ActionTest < Hanami::Minitest::Test
            test "pending" do
              skip "Add tests for MySlice actions"
            end
          end
        end
      EXPECTED

      assert_equal action_test, @fs.read("test/slices/my_slice/action_test.rb")
      assert_equal "", @fs.read("test/slices/my_slice/actions/.keep")
    end
  end

  def test_skips_existing_files
    within_application_directory do
      @fs.write("test/slices/main/action_test.rb", "# my test\n")
      @fs.write("test/slices/main/actions/.keep", "")

      @subject.call(name: "main")

      assert_equal "# my test\n", @fs.read("test/slices/main/action_test.rb")
      assert_includes @stdout.string, "skip  test/slices/main/action_test.rb"
      assert_includes @stdout.string, "skip  test/slices/main/actions/"
    end
  end

  def test_overwrites_existing_files_when_force_given
    within_application_directory do
      @fs.write("test/slices/main/action_test.rb", "# my test\n")
      @fs.write("test/slices/main/actions/.keep", "")

      @subject.call(name: "main", force: true)

      assert_includes @fs.read("test/slices/main/action_test.rb"), "class ActionTest < Hanami::Minitest::Test"
      assert_includes @stdout.string, "update  test/slices/main/action_test.rb"
      assert_includes @stdout.string, "update  test/slices/main/actions/"
    end
  end

  private

  def within_application_directory(app: "Bookshelf")
    root = @fs.join(TMP, SecureRandom.uuid)
    dir = @fs.join(root, app)

    @fs.mkdir(dir)
    @fs.chdir(dir) do
      app_code = <<~CODE
        # frozen_string_literal: true

        require "hanami"

        module #{app}
          class App < Hanami::App
          end
        end
      CODE
      @fs.write("config/app.rb", app_code)

      routes = <<~CODE
        # frozen_string_literal: true

        require "hanami/routes"

        module #{app}
          class Routes < Hanami::Routes
            define do
              root { "Hello from Hanami" }
            end
          end
        end
      CODE
      @fs.write("config/routes.rb", routes)

      yield
    end
  ensure
    @fs.delete_directory(root)
  end
end
