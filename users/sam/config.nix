# these values describe me instead of a reusable home feature
rec {
  name = "sam";
  home = "/home/${name}";
  flakePath = "${home}/zeros";
  stateVersion = "25.05";

  identity = {
    fullName = name;
    email = "aquaticcalf@proton.me";
  };
}
