import React from "react";

function getChildOfType<T>(children: React.ReactNode, type: React.FC<T>): React.ReactElement<T> | null {
  return React.Children.toArray(children).find(
    (child: React.ReactNode) => React.isValidElement(child) && child.type === type,
  ) as React.ReactElement<T> | null;
}

function getChildrenOfType<T>(children: React.ReactNode, type: React.FC<T>): React.ReactElement<T>[] {
  return React.Children.toArray(children).filter(
    (child: React.ReactNode) => React.isValidElement(child) && child.type === type,
  ) as React.ReactElement<T>[];
}

export { getChildOfType, getChildrenOfType };
