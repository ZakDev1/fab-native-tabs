import React from "react";

export interface IconProps {
  default: string;
  selected?: string;
}

export interface LabelProps {
  children: string;
}

export interface TriggerProps {
  name: string;
  children: React.ReactNode;
}

export interface ActionButtonProps {
  onPress: () => void;
  label: string;
  children?: React.ReactNode;
}

export interface TabsProps {
  children: React.ReactNode;
  onTabChange?: (name: string) => void;
}
