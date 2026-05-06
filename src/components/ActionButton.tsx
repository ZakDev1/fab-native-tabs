import React from "react";
import { IconProps, ActionButtonProps } from "../types";

const Icon: React.FC<IconProps> = () => null;

const ActionButton = Object.assign(((_props: ActionButtonProps) => null) as React.FC<ActionButtonProps>, {
  Icon,
});

export { ActionButton };
