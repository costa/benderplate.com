WICKED_PDF_HELPER_SERVER_URI = ENV['WICKED_PDF_HELPER_SERVER_URI']
WICKED_PDF_TMP_DIR_PATH = ENV.fetch('WICKED_PDF_TMP_DIR_PATH', '/tmp')

WickedPdf.configure do |config|
  # Layout file to be used for all PDFs
  # (but can be overridden in `render :pdf` calls)
  # layout: 'pdf.html',

  rack_up = caller.map(&:to_s).grep(/rack.*server/i).any?  # SEE https://stackoverflow.com/a/49598328/714287
  if rack_up && Rails.configuration.asset_host.blank? && WICKED_PDF_HELPER_SERVER_URI.present?
    # NOTE this requires the rails server to support concurrent requests
    class WickedPdf
      def pdf_from_html_file(filepath, options)
        pdf_from_url("#{WICKED_PDF_HELPER_SERVER_URI}#{filepath}", options)
      end
    end

    # SEE https://github.com/mileszs/wicked_pdf/issues/779#issuecomment-932406821 : config[:disable_smart_shrinking] = true

    ENV['XDG_RUNTIME_DIR'] = '/tmp/runtime-root'  # NOTE (default) stupid wkhtmltopdf
    # TODO! https://github.com/mileszs/wicked_pdf/issues/1140
    # TODO! config[:log_level] = :warn
    # TODO! config[:raise_on_all_errors] = true
  else
    config[:enable_local_file_access] = true
  end
  config.temp_path = WICKED_PDF_TMP_DIR_PATH
end
