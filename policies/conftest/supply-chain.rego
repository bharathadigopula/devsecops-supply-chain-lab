package main

deny contains msg if {
  input.image.baseImagePinnedByDigest != true
  msg := "container base image must be pinned by digest"
}

deny contains msg if {
  input.image.runsAsNonRoot != true
  msg := "container image must run as a non-root user"
}

deny contains msg if {
  input.image.packageManagersRemoved != true
  msg := "runtime package managers must be removed from the final image"
}

deny contains msg if {
  input.image.hasHealthcheck != true
  msg := "container image must define a healthcheck"
}

deny contains msg if {
  input.pipeline.secretScanRequired != true
  msg := "pipeline must require secret scanning"
}

deny contains msg if {
  input.pipeline.sbomRequired != true
  msg := "pipeline must require SBOM generation"
}

deny contains msg if {
  input.pipeline.vulnerabilityScanRequired != true
  msg := "pipeline must require vulnerability scanning"
}

deny contains msg if {
  input.pipeline.dockerfileLintRequired != true
  msg := "pipeline must require Dockerfile linting"
}

deny contains msg if {
  input.pipeline.workflowLintRequired != true
  msg := "pipeline must require workflow linting"
}

deny contains msg if {
  input.pipeline.policyScanRequired != true
  msg := "pipeline must require policy scanning"
}

deny contains msg if {
  input.release.sbomFormat != "cyclonedx-json"
  msg := "release evidence must use cyclonedx-json SBOM format"
}

deny contains msg if {
  input.release.maxAllowedSeverity != "critical"
  msg := "release evidence must fail on critical vulnerabilities"
}

deny contains msg if {
  input.release.requiresManualExceptionReview != true
  msg := "release exceptions must require manual review"
}
