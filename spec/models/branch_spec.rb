require 'rails_helper'

RSpec.describe Branch, type: :model do
  it "es válido con dirección y coordenadas" do
    bank = Bank.create!(name: "Test Bank")
    branch = bank.branches.build(address: "Av X", latitude: -12.0, longitude: -77.0)
    expect(branch).to be_valid
  end

  it "no es válido sin dirección" do
    bank = Bank.create!(name: "Test Bank")
    branch = bank.branches.build(latitude: -12.0, longitude: -77.0)
    expect(branch).not_to be_valid
  end
end
