let
  user = "cuskiy";
in
{
  sops.secrets = {
    deepseek_api_key = {
      owner = user;
      mode = "0400";
    };
    openscale_api_key = {
      owner = user;
      mode = "0400";
    };
    cf_relay_api_key = {
      owner = user;
      mode = "0400";
    };
    github_token = {
      owner = user;
      mode = "0400";
    };
  };
}
