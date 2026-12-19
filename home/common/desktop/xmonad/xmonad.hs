import           XMonad
import           XMonad.Actions.CopyWindow
import           XMonad.Actions.OnScreen
import           XMonad.Hooks.DynamicLog
import           XMonad.Hooks.EwmhDesktops
import           XMonad.Hooks.ManageDocks
import           XMonad.Hooks.ManageHelpers
import           XMonad.Hooks.SetWMName
import           XMonad.Hooks.StatusBar
import           XMonad.Hooks.StatusBar.PP
import           XMonad.Layout.Grid
import           XMonad.Layout.LayoutModifier (ModifiedLayout)
import           XMonad.Layout.MultiToggle
import           XMonad.Layout.MultiToggle.Instances
import           XMonad.Layout.NoBorders
import           XMonad.Layout.Renamed
import           XMonad.Layout.SimpleDecoration
import           XMonad.Layout.SimpleFloat
import           XMonad.Layout.Spacing
import           XMonad.Layout.Tabbed
import           XMonad.Prompt
import           XMonad.Prompt.FuzzyMatch
import           XMonad.Prompt.Input
import qualified XMonad.StackSet as W
import           XMonad.Util.ClickableWorkspaces
import           XMonad.Util.Dmenu
import           XMonad.Util.EZConfig
import qualified XMonad.Util.ExtensibleState as XS
import           XMonad.Util.Hacks (fixSteamFlicker)
import           XMonad.Util.Loggers
import qualified XMonad.Util.NamedScratchpad as NSP
import           XMonad.Util.PureX (toX)
import           XMonad.Util.Run (spawnPipe, runProcessWithInput)
import           XMonad.Util.SpawnOnce


import           Data.List (intercalate)
import           Data.List.NonEmpty (toList, NonEmpty)
import           Data.Maybe
import           Text.Printf (printf)

import qualified Data.Text as T
import qualified Data.Text.IO as TIO

--  Default programs
terminal, browser, launcher, emacs :: String
terminal = "alacritty"
browser  = "firefox"
launcher = "dmenu_path | dmenu.sh | ${SHELL:-\"/bin/sh\"}"
emacs = "emacsclient -c"
fileBrowser = "nemo"

-- Colours
fg, fgDim, hl, bg :: String
fg = "#e0e0e0"
fgDim = "#4f4f4f"
hl = "#273323"
bg = "#1a1a1a"

data BrightnessState = BrightnessState { brightness :: Float }

instance ExtensionClass BrightnessState where
  initialValue = BrightnessState { brightness = 1.0 }

main :: IO ()
main = xmonad
  . withEasySB (statusBarProp "xmobar" (clickablePP myXmobarPP)) toggleStrutsKey
  . docks
  . ewmhFullscreen
  . ewmh
  $ myConfig
  where
    toggleStrutsKey :: XConfig Layout -> (KeyMask, KeySym)
    toggleStrutsKey XConfig{ modMask = m } = (m, xK_VoidSymbol)

data Power = Power

instance XPrompt Power where
  showXPrompt       Power = "> "
  commandToComplete _ c  = c
  nextCompletion      _  = getNextCompletion

myPromptConfig :: XPConfig
myPromptConfig = def
  { bgColor = bg
  , fgColor = fg
  , borderColor = fg
  , alwaysHighlight = True
  , promptBorderWidth = 1
  , height = 30
  , position = CenteredAt { xpCenterY = 0.4, xpWidth = 0.3 }
  , font = "xft:Iosevka:size=12"
  , maxComplRows = Just 20
  , maxComplColumns = Just 1
  }

switchAudioInput :: X ()
switchAudioInput =
  mkXPrompt Power myPromptConfig
  (mkComplFunFromList' def ["headphones", "speakers"]) handle
  where
    handle "headphones" = spawn "pactl set-default-sink 'alsa_output.pci-0000_13_00.6.analog-stereo' && notify-send 'Switched to headphones'"
    handle "speakers" = spawn "pactl set-default-sink 'alsa_output.pci-0000_03_00.1.hdmi-stereo-extra1' && notify-send 'Switched to speakers'"
    handle opt = spawn $ "notify-send 'Unknown option: " ++ show opt ++ "'"

adjustBrightness :: Float -> X ()
adjustBrightness delta = do
    s <- XS.get
    let newBrightness = brightness s + delta
    let clampedBrightness = max 0 (min 1.0 newBrightness)
    XS.put $ s { brightness = clampedBrightness }
    spawn $ "xrandr --output HDMI-2 --brightness " ++ show clampedBrightness
    spawn $ "xrandr --output DP-2 --brightness " ++ show clampedBrightness
    spawn $ "notify-send -t 1000 -h int:value:"
      ++ show (clampedBrightness * 100)
      ++ " \"Brightness\""

adjustVolume :: Int -> X ()
adjustVolume delta
  | delta > 0 = f $ "pamixer -i " ++ show delta
  | delta < 0 = f $ "pamixer -d " ++ show (abs delta)
  | otherwise = spawn "notify-send -t 1000 \"Unknown value\""
  where
    f = spawn . (++ " && notify-send -t 1000 -h int:value:$(pamixer --get-volume) \"Volume\"")

data ScratchpadState = ScratchpadState String

instance ExtensionClass ScratchpadState where
  initialValue = ScratchpadState "org"

activatePreviousScratchpad = do
  (ScratchpadState previous) <- XS.get
  NSP.namedScratchpadAction myScratchpads previous

activateScratchpad n =
  XS.put (ScratchpadState n) >> NSP.namedScratchpadAction myScratchpads n

myConfig = def
    { modMask    = mod4Mask
    , layoutHook = myLayout
    , manageHook = myManageHook
    , borderWidth = 0
    , normalBorderColor = bg
    , focusedBorderColor = hl
    , startupHook = myStartupHook
    , handleEventHook = fixSteamFlicker
    }
  `additionalKeysP`
    [ ("M-b"                    , spawn Main.browser)
    , ("M-<Return>"             , spawn Main.terminal)
    , ("M-S-q"                  , kill)
    , ("M-e"                    , spawn Main.emacs)
    , ("M-x"                    , spawn Main.launcher)
    , ("M-q"                    , refresh)
    , ("M-s"                    , spawn "maim -s | xclip -selection clipboard -t image/png")
    , ("M-<U>"                  , adjustBrightness 0.05)
    , ("M-<D>"                  , adjustBrightness (-0.05))
    , ("M-S-e"                  , spawn fileBrowser)
    , ("M-S-f"                  , sendMessage (Toggle NBFULL) >> sendMessage ToggleStruts)
    , ("M-f"                    , sendMessage $ Toggle TABBED)
    , ("<XF86AudioRaiseVolume>" , adjustVolume (5))
    , ("<XF86AudioLowerVolume>" , adjustVolume (-5))
    , ("<XF86MonBrightnessDown>", spawn "brightnessctl set 5%-")
    , ("<XF86MonBrightnessUp>"  , spawn "brightnessctl set +5%")
    , ("M-S-p"                  , spawn "dmenu-powermenu")
    , ("M-p"                    , windows copyToAll) -- Pin to all workspaces
    , ("M-S-a"                  , killAllOtherCopies) -- remove window from all but current
    , ("M-S-l"                  , spawn "i3lock 5 3") -- lock screen
    , ("M-m"                    , activateScratchpad "music")
    , ("M-c"                    , activateScratchpad "ghci")
    , ("M-<Tab>"                , activatePreviousScratchpad)
    , ("M-a"                    , switchAudioInput)
    , ("M-S-n"                  , spawn "dmenu-nix")
    , ("M-<Esc>"                , spawn "find-cursor --color white")
    ] ++ map (workspaceBinding 0) [1..7] ++ map (workspaceBinding 1) [8..9]
    where workspaceBinding screenId ws =
            let id = show ws
            in ("M-" ++ id, windows $ viewOnScreen screenId id)

-- Window rules
rectCentered :: Rational -> W.RationalRect
rectCentered percentage = W.RationalRect offset offset percentage percentage
  where
    offset = (1 - percentage) / 2

myScratchpads =
  [ NSP.NS "music" (Main.terminal ++ " -T music-scratchpad -e ncmpcpp") (title =? "music-scratchpad") $ NSP.customFloating (rectCentered 0.4)
  , NSP.NS "ghci" (Main.terminal ++ " -T ghci-scratchpad -e ghci") (title =? "ghci-scratchpad") $ NSP.customFloating (rectCentered 0.4)
  ]

myManageHook :: ManageHook
myManageHook = composeAll
    [ className =? "Gimp" --> doFloat
    , className =? "Peek" --> doFloat
    , className =? "Yad"  --> doCenterFloat
    , isFullscreen        --> doFullFloat
    , isDialog            --> doFloat
    ] <+> NSP.namedScratchpadManageHook myScratchpads

myStartupHook = do
  spawnOnce "xsetroot -cursor_name Quintom_Ink"

  -- Fixes `xdg-open`. See here:
  --  https://www.reddit.com/r/NixOS/comments/193hk48/comment/khbtfy9/?utm_source=share&utm_medium=web3x&utm_name=web3xcss&utm_term=1&utm_content=share_button
  spawnOnce "systemctl --user import-environment PATH && systemctl --user restart xdg-desktop-portal.service"
  setWMName "LG3D"
  spawnOnce "lxqt-policykit-agent"

data TABBED = TABBED deriving (Read, Show, Eq, Typeable)

borders :: LayoutClass l a => l a -> ModifiedLayout WithBorder l a
borders = withBorder 4

instance Transformer TABBED Window where
    transform _ x k = k (borders $ windowSpacing 10 $ tabbed shrinkText decoTheme) (const x)
      where windowSpacing n = spacingRaw False (Border n n n n) True (Border 0 0 0 0) True

decoTheme = def { activeColor = hl
                , inactiveColor = bg
                , activeTextColor = fg
                , inactiveTextColor = fg
                , activeBorderWidth = 0
                , inactiveBorderWidth = 0
                , fontName = "xft:Iosevka:size=8"
                , decoHeight = 22
                , decoWidth = 10000 }

windowDecorations = simpleDeco shrinkText decoTheme

myLayout =
  avoidStruts
  . mkToggle (single NBFULL)
  . mkToggle (single TABBED)
  . windowDecorations
  . spacingWithEdge 5
  $ borders (named "1/2" (Tall 1 (3/100) (1/2)))
  ||| borders (named "2/3" (Tall 1 (3/100) (2/3)))

sep = "   "

myXmobarPP :: PP
myXmobarPP = filterOutWsPP [NSP.scratchpadWorkspaceTag] $ def
    { ppSep             = sep
    , ppWsSep           = "  "
    , ppVisible         = (ppColor fgDim)
    , ppCurrent         = (ppColor fg)
    , ppHidden         = (ppColor fgDim)
    , ppLayout          = (ppColor fg)
    , ppOrder           = \[ws,layout,_] -> [ws]
    }
  where
    ppColor :: String -> String -> String
    ppColor c = xmobarColor c ""
