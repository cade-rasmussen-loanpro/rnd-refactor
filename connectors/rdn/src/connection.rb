(lambda do
    dir = File.dirname(File.expand_path(__FILE__))
    lms = eval(File.read(File.join(dir, '../../lib/lms/api_connection.rb')))
    rdn = eval(File.read(File.join(dir, '../../lib/rdn/api_connection.rb')))
    {
      fields: lms[:fields] + rdn[:fields],
      authorization: lms[:authorization],
      base_uri: lms[:base_uri]
    }
  end).call