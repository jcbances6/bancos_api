class BankBlueprint < Blueprinter::Base
  identifier :id
  fields :name

  view :normal do
    association :branches, blueprint: BranchBlueprint
  end
end
