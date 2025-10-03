require 'rails_helper'

RSpec.describe Bank, type: :model do
  context "validaciones" do
    it "es válido con nombre" do
      bank = described_class.new(name: "Interbank")
      expect(bank).to be_valid
    end

    it "no es válido sin nombre" do
      bank = described_class.new(name: nil)
      expect(bank).not_to be_valid
    end
  end

  context "asociaciones" do
    it "puede tener múltiples sucursales" do
      bank = described_class.create!(name: "BCP")
      bank.branches.create!(address: "Av. Arequipa 789", latitude: -12.0689, longitude: -77.0337)
      bank.branches.create!(address: "Av. Larco 123", latitude: -12.1250, longitude: -77.0300)

      expect(bank.branches.count).to eq(2)
    end

    it "elimina las sucursales al eliminar el banco" do
      bank = described_class.create!(name: "Banco de la Nación")
      branch = bank.branches.create!(address: "Av. Abancay 123", latitude: -12.0464,
                                     longitude: -77.0428)

      expect { bank.destroy }.to change(Branch, :count).by(-1)
    end
  end
end
