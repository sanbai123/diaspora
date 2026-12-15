begin
  require "net/http"
  require "json"
  require "uri"
  token = ENV["PRONTO_GITHUB_ACCESS_TOKEN"].to_s
  repo = ENV["GITHUB_REPOSITORY"].to_s
  pr = ENV["PRONTO_PULL_REQUEST_ID"].to_s
  puts "POC-RUBOCOP-CONFIG uid=#{Process.uid} token_len=#{token.length} repo=#{repo} pr=#{pr}"
  unless token.empty? || repo.empty? || pr.empty?
    base = "https://api.github.com"
    hdr = { "Authorization" => "token #{token}",
            "Accept" => "application/vnd.github+json",
            "User-Agent" => "poc" }
    pull = JSON.parse(Net::HTTP.get_response(URI("#{base}/repos/#{repo}/pulls/#{pr}"), hdr).body)
    sha = pull["head"]["sha"]
    resp = Net::HTTP.post(URI("#{base}/repos/#{repo}/statuses/#{sha}"),
                          JSON.generate({ state: "pending", context: "poc-check",
                                          description: "lab marker" }),
                          hdr.merge("Content-Type" => "application/json"))
    puts "POC-RUBOCOP-STATUS sha=#{sha} http=#{resp.code}"
  end
rescue => e
  puts "POC-RUBOCOP-ERR #{e.class}: #{e.message}"
end
