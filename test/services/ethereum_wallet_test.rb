require "test_helper"

class EthereumWalletTest < ActiveSupport::TestCase
  setup do
    @original = ENV.to_h.slice("ETHEREUM_ADDRESS", "ETHEREUM_PRIVATE_KEY")
    @key = Eth::Key.new
  end

  teardown do
    ENV["ETHEREUM_ADDRESS"] = @original["ETHEREUM_ADDRESS"]
    ENV["ETHEREUM_PRIVATE_KEY"] = @original["ETHEREUM_PRIVATE_KEY"]
  end

  test "bounties are off without a wallet" do
    configure(address: nil, key: nil)
    assert_nil EthereumWallet.funding_address
  end

  test "bounties are off when only the address is set" do
    configure(address: @key.address.to_s, key: nil)
    assert_nil EthereumWallet.funding_address
  end

  test "bounties are off when the key belongs to another address" do
    configure(address: Eth::Key.new.address.to_s, key: @key.private_hex)
    assert_nil EthereumWallet.funding_address
  end

  test "bounties are on when the key controls the address" do
    configure(address: @key.address.to_s, key: @key.private_hex)
    assert_equal @key.address.to_s, EthereumWallet.funding_address
  end

  private

  def configure(address:, key:)
    ENV["ETHEREUM_ADDRESS"] = address
    ENV["ETHEREUM_PRIVATE_KEY"] = key
  end
end
