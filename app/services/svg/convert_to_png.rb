# frozen_string_literal: true

require "timeout"

# Converts an SVG image to a PNG image with rsvg-convert.
#
# Active Storage blocks the SVG loader of vips (CVE-2026-66066), because an SVG
# file can refer to other files of the server. Do not turn on that loader. The
# separate process reads the image from the standard input, so the image has no
# base address and librsvg does not load the files that the image refers to.
class Svg::ConvertToPng < ApplicationService
  class Error < StandardError
  end

  MAX_SIZE = 800
  COMMAND = [
    "rsvg-convert",
    "--width",
    MAX_SIZE.to_s,
    "--height",
    MAX_SIZE.to_s,
    "--keep-aspect-ratio",
    "--format",
    "png"
  ].freeze
  TTL = 10

  def initialize(svg)
    super()

    @svg = svg
  end

  def call
    with_temp_file do |input|
      with_temp_file do |output|
        input.write(@svg)
        input.rewind
        convert(input, output)
        output.rewind
        output.read
      end
    end
  end

  private

  def with_temp_file(&)
    Tempfile.create("svg", binmode: true, &)
  end

  def convert(input, output)
    status = wait_for(start(input, output))

    raise Error, "#{COMMAND.first} cannot convert the SVG image" unless status.success?
  end

  # The process gets only PATH, because the environment contains secrets.
  def start(input, output)
    Process.spawn(
      ENV.to_h.slice("PATH"),
      *COMMAND,
      in: input,
      out: output,
      err: File::NULL,
      unsetenv_others: true
    )
  rescue Errno::ENOENT
    raise Error, "#{COMMAND.first} is not installed"
  end

  # An exception can come from a time limit of the caller too. The process must
  # not continue after it.
  def wait_for(pid)
    status = nil
    Timeout.timeout(TTL) { status = Process.wait2(pid).last }
  rescue Timeout::Error
    raise Error, "#{COMMAND.first} did not stop in #{TTL} seconds"
  ensure
    stop(pid) unless status
  end

  def stop(pid)
    Process.kill(:KILL, pid)
    Process.wait(pid)
  rescue Errno::ESRCH, Errno::ECHILD
    nil
  end
end
