# CMake configuration hook for mod-twow-bot-xp-lock

if(TORTOISE_MODULE_CMAKE_PHASE STREQUAL "POST_TARGETS")

  set(TORTOISE_BOT_XP_LOCK_TARGET "")
  if(TORTOISE_CURRENT_MODULE_LINKAGE STREQUAL "static")
    if(TARGET modules)
      set(TORTOISE_BOT_XP_LOCK_TARGET modules)
    endif()
  elseif(TORTOISE_CURRENT_MODULE_LINKAGE STREQUAL "dynamic")
    GetModuleProjectName("${TORTOISE_CURRENT_MODULE}" BOT_XP_LOCK_TARGET)
    if(BOT_XP_LOCK_TARGET AND TARGET "${BOT_XP_LOCK_TARGET}")
      set(TORTOISE_BOT_XP_LOCK_TARGET "${BOT_XP_LOCK_TARGET}")
    endif()
  endif()

  if(TORTOISE_BOT_XP_LOCK_TARGET)
    GetPathToModuleSource("${TORTOISE_CURRENT_MODULE}" _xp_lock_source_dir)
    CollectModuleSourceFiles("${_xp_lock_source_dir}" _xp_lock_module_sources)

    # -------------------------------------------------------------------------
    # Discover TortoiseBots (Native Modular Companion Engine for tortoise-wow)
    # -------------------------------------------------------------------------
    set(TORTOISEBOTS_FOUND FALSE)
    if(NOT DEFINED MODULE_TORTOISEBOTS OR NOT "${MODULE_TORTOISEBOTS}" STREQUAL "disabled")
      set(TORTOISEBOTS_SEARCH_PATHS
        "${CMAKE_SOURCE_DIR}/modules/TortoiseBots"
        "${CMAKE_SOURCE_DIR}/../TortoiseBots"
        "${CMAKE_CURRENT_LIST_DIR}/../TortoiseBots"
      )
      foreach(SEARCH_PATH ${TORTOISEBOTS_SEARCH_PATHS})
        if(EXISTS "${SEARCH_PATH}/runtime/BotManager.h")
          set(TORTOISEBOTS_ROOT "${SEARCH_PATH}")
          set(TORTOISEBOTS_FOUND TRUE)
          break()
        endif()
      endforeach()
    endif()

    if(_xp_lock_module_sources)
      # Scope module-only definitions and include paths to this module's sources.
      # Never touch the shared `modules` target: other modules test
      # `#if defined(HAVE_TORTOISEBOTS)`, so defining it there changes their build.
      if(TORTOISEBOTS_FOUND)
        message(STATUS "mod-twow-bot-xp-lock: Discovered TortoiseBots at ${TORTOISEBOTS_ROOT}")
        set(_xp_lock_compile_definitions
          "HAVE_TORTOISEBOTS=1"
          "MANGOSBOT_ZERO=1"
          "CMANGOS=1")
        set(_xp_lock_module_include_dirs
          "${TORTOISEBOTS_ROOT}"
          "${TORTOISEBOTS_ROOT}/ai"
          "${TORTOISEBOTS_ROOT}/ai/playerbot"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy/actions"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy/triggers"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy/values"
          "${TORTOISEBOTS_ROOT}/host"
          "${TORTOISEBOTS_ROOT}/runtime")
        set_source_files_properties(${_xp_lock_module_sources} PROPERTIES
          COMPILE_DEFINITIONS "${_xp_lock_compile_definitions}"
          INCLUDE_DIRECTORIES "${_xp_lock_module_include_dirs}")
      else()
        message(STATUS "mod-twow-bot-xp-lock: Running in Standalone Core mode (Profile A)")
      endif()
    endif()

    target_compile_features("${TORTOISE_BOT_XP_LOCK_TARGET}" PRIVATE cxx_std_17)

    unset(TORTOISE_BOT_XP_LOCK_TARGET)
    unset(BOT_XP_LOCK_TARGET)
    unset(_xp_lock_source_dir)
    unset(_xp_lock_module_sources)
    unset(_xp_lock_compile_definitions)
    unset(_xp_lock_module_include_dirs)
    unset(TORTOISEBOTS_FOUND)
    unset(TORTOISEBOTS_ROOT)
    unset(TORTOISEBOTS_SEARCH_PATHS)
    unset(SEARCH_PATH)
  endif()

endif()
