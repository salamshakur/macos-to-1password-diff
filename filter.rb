# purpose: code to help filter from my old password list, what is missing from the new list

require 'csv'
require 'set'
require "uri"

def main_domain(url_or_host)
    return nil if url_or_host.nil? || url_or_host.strip.empty?

    begin
        host = URI.parse(url_or_host).host || url_or_host
    rescue URI::InvalidURIError
        host = url_or_host
    end

    host = host.downcase.sub(/\.\z/, "")
    parts = host.split('.')
    return nil if parts.empty?
    return parts[-2] if parts.length >= 2
    parts[0]
end

old_list = './old_passwords.csv'
new_list = './new_passwords.csv'

new_account_keys = Set.new
CSV.foreach(new_list, headers: true) do |row|
	domain = main_domain(row['Url'])
	username = (row['Username'] || '').strip.downcase
	new_account_keys.add([domain, username]) if domain
end

missing_rows = []
seen_old_keys = Set.new
CSV.foreach(old_list, headers: true) do |row|
	domain = main_domain(row['URL'])
	username = (row['Username'] || '').strip.downcase
	key = [domain, username]
	next unless domain
	next if new_account_keys.include?(key)
	next if seen_old_keys.include?(key)
	missing_rows << row
	seen_old_keys.add(key)
end

# Output summary and write a CSV with the missing rows
puts "Missing account pairs count: #{missing_rows.length}"
puts missing_rows.map { |r| "#{main_domain(r['URL'])} | #{r['Username']}" }.uniq.sort.join("\n")

output_file = './missing_from_new.csv'
CSV.open(output_file, 'w') do |csv|
    csv << old_headers = ['Title', 'URL', 'Username', 'Password', 'Notes', 'OTPAuth']
    missing_rows.each do |row|
        csv << old_headers.map { |h| row[h] }
    end
end

puts "\nWrote #{missing_rows.length} rows to #{output_file}"