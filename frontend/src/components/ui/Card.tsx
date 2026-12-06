import type { HTMLAttributes, ReactNode } from "react";

type CardProps = HTMLAttributes<HTMLElement> & {
  children: ReactNode;
  padding?: "none" | "sm" | "md" | "lg";
};

export default function Card({
  children,
  className = "",
  padding = "md",
  ...props
}: CardProps) {
  return (
    <section
      className={`ui-card ui-card--${padding} ${className}`.trim()}
      {...props}
    >
      {children}
    </section>
  );
}
