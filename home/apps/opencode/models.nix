let
  balanced = "openai/gpt-6.2-sol";
  expressive = "openai/gpt-6.1-terra";
in
{
  ruby = "${balanced}#medium";
  onyx = "${balanced}#high";
  quartz = "${balanced}#high";
  obsidian = "${balanced}#high";
  opal = "${expressive}#low";
  celestine = "${expressive}#medium";
}
