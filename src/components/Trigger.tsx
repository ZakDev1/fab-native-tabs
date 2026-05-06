import React from "react";
import { IconProps, LabelProps, TriggerProps } from "../types";

const Icon: React.FC<IconProps> = () => null;
const Label: React.FC<LabelProps> = () => null;

const Trigger = Object.assign(((_props: TriggerProps) => null) as React.FC<TriggerProps>, { Icon, Label });

export { Trigger, Icon, Label };
