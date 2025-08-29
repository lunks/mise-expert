function PLUGIN:Available(_)
  -- Expert currently publishes only "nightly" builds.
  -- We expose this as the only available version for now.
  return {
    { version = "nightly", note = "Latest nightly build" },
  }
end
