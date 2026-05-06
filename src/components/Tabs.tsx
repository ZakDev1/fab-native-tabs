import React, { useState, useCallback } from "react";
import { requireNativeViewManager } from "expo-modules-core";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { ActionButton } from "./ActionButton";
import { Trigger } from "./Trigger";
import { getChildOfType, getChildrenOfType } from "../utils";
import { TabsProps } from "../types";
import { styles } from "../styles";

const NativeFabTabsView = requireNativeViewManager("FabNativeTabs");

function TabsComponent({ children, onTabChange }: TabsProps) {
  const [selectedIndex, setSelectedIndex] = useState(0);
  const { bottom } = useSafeAreaInsets();

  const triggers = getChildrenOfType(children, Trigger);
  const actionButton = getChildOfType(children, ActionButton);

  const tabs = triggers.map((trigger) => {
    const icon = getChildOfType(trigger.props.children, Trigger.Icon);
    const label = getChildOfType(trigger.props.children, Trigger.Label);

    return {
      value: trigger.props.name,
      title: label?.props.children ?? trigger.props.name,
      systemImage: icon?.props.default ?? "circle",
      selectedSystemImage: icon?.props.selected ?? icon?.props.default ?? "circle",
    };
  });

  const actionIcon = actionButton ? getChildOfType(actionButton.props.children, ActionButton.Icon) : null;

  const fabSystemImage = actionIcon?.props.default ?? "plus";
  const fabAccessibilityLabel = actionButton?.props.label ?? "";
  const onFabPress = actionButton?.props.onPress ?? (() => {});
  const showFab = !!actionButton;

  const handleTabChange = useCallback(
    (index: number) => {
      setSelectedIndex(index);
      const name = triggers[index]?.props.name;
      if (name) onTabChange?.(name);
    },
    [triggers, onTabChange],
  );

  return (
    <NativeFabTabsView
      tabs={tabs}
      selectedIndex={selectedIndex}
      fabSystemImage={fabSystemImage}
      fabAccessibilityLabel={fabAccessibilityLabel}
      showFab={showFab}
      onTabChange={(e: any) => handleTabChange(e.nativeEvent.index)}
      onFabPress={onFabPress}
      style={[styles.tabBar, { bottom: bottom === 0 ? 21 : bottom }]}
    />
  );
}

export const Tabs = Object.assign(TabsComponent, {
  Trigger,
  ActionButton,
});
