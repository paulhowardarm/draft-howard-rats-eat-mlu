---
title: "EAT Claims for the Measure-Log-Use (MLU) Attestation Pattern"
abbrev: "EAT-MLU"
category: std

docname: draft-howard-rats-eat-mlu-latest
submissiontype: IETF  # also: "independent", "editorial", "IAB", or "IRTF"
number:
date:
consensus: true
v: 3
area: "Security"
workgroup: "Remote ATtestation ProcedureS"
keyword:
 - RATS
 - attestation
 - measurement
 - log
 - endorsement
 - reference value
venue:
  group: "Remote ATtestation ProcedureS"
  type: "Working Group"
  mail: "rats@ietf.org"
  arch: "https://mailarchive.ietf.org/arch/browse/rats/"
  github: "paulhowardarm/draft-howard-rats-eat-mlu"
  latest: "https://paulhowardarm.github.io/draft-howard-rats-eat-mlu/draft-howard-rats-eat-mlu.html"

author:
- ins: P. Howard
  name: Paul Howard
  organization: Arm
  email: paul.howard@arm.com
- ins: T. Fossati
  name: Thomas Fossati
  organization: NVIDIA
  email: tfossati@nvidia.com

normative:
  RFC10013:

informative:

...

--- abstract

This document defines an Entity Attestation Token (EAT) claim for reporting the contents of integrity registers and a data type for locating Reference Integrity Manifests (RIMs).
An EAT profile can use these definitions to support Measure-Log-Use attestation, in which the Attester reports register values in Evidence and supplies the corresponding event log separately.


--- middle

# Introduction {#intro}

In the Measure-Log-Use (MLU) pattern, an Attester measures a component before using it, records the event in a log, and incorporates the measurement into an integrity register.
The Attester reports the resulting register values in an Entity Attestation Token (EAT) {{!RFC9711}} and makes the event log available separately.
This lets an EAT profile cover events with different semantics using a single claim.

A Verifier can replay the measurements in the log and compare the resulting values with the attested register contents.
To appraise the events themselves, the Verifier may need Endorsements or Reference Values from the supply-chain actors responsible for the measured components {{?RFC9334}}.
An event log entry can identify sources of Reference Integrity Manifests (RIMs) that carry this material.

This document defines the Integrity Registers claim and a reusable RIM Sources data type.
The EAT profile and the event log format determine how the log is conveyed, how events update registers, and where RIM sources appear.


# Conventions and Definitions

{::boilerplate bcp14-tagged}

# Information Model {#infomodel}

An integrity register is identified by a name or a number within the attested environment.
Its reported contents comprise the hash algorithm used by the register and one digest representing its value when the Attester sampled it.
A set of integrity registers reports one or more such observations.
For example, a Verifier can use the register identifier to select the events that contributed to that register and the algorithm identifier to replay them.

A RIM source describes where and how a consumer can request one or more manifests relevant to an event.
A source can identify a service and the selection criteria it accepts, a URI template and the identifiers to expand into it, or individual manifest URIs.
A set of RIM sources carries one or more such descriptions.
The authority of the statements in a retrieved manifest is established during appraisal ({{security}}).

# Data Models {#datamodels}

The following definitions use the Concise Data Definition Language (CDDL) {{!RFC8610}} and the control operators in {{!RFC9741}}.
The CBOR examples use diagnostic notation {{!RFC8949}}.

## RIM Sources {#rim-sources}

The CBOR type `rim-sources` is a non-empty array.
Each element is a map whose CBOR tag identifies the retrieval mechanism.
The CoSERV query and selector types are defined in {{!I-D.ietf-rats-coserv}}.

~~~cddl
{::include-fold cddl/rim-sources.cddl}
~~~

### CoSERV with RIM identifiers

Tag 88 pairs the base URI of a CoSERV service (key 1) with one or more RIM selectors (key 2).
The consumer uses the selectors as the `rim-selector` field of a CoSERV query by RIM identifier.
Each selector identifies the kind of identifier and its value.
The following example requests manifests by CoMID and CoRIM identifier ({{?I-D.ietf-rats-corim}}).

~~~cbor-diag
{::include-fold cddl/examples/rimsource-coserv.diag}
~~~

### CoSERV with an embedded query

Tag 89 supplies the service base URI (key 1) and a byte string containing the CBOR encoding of a CoSERV `query` map (key 2).
The consumer uses that map as the query field of its CoSERV request.
The optional method (key 3) is either `GET` or `QUERY` and defaults to `GET`.
The example requests source artifacts for the reference values of a particular controller model.

~~~cbor-diag
{::include-fold cddl/examples/rimsource-coserv-embedded.diag}
~~~

### URI template

Tag 90 supplies a URI template {{!RFC6570}} (key 1) and one or more text selectors (key 2).
The consumer expands the template once per selector, binding the variable `id` to that selector.
The first expansion yields `https://rims.example.com/manifests/controller-boot-1.4.cbor`.

~~~cbor-diag
{::include-fold cddl/examples/rimsource-uri-template.diag}
~~~

### Static URIs

Tag 91 supplies one or more manifest URIs in the array at key 1.
The consumer can retrieve a manifest directly from each listed URI.

~~~cbor-diag
{::include-fold cddl/examples/rimsource-static-uri.diag}
~~~

## Integrity Registers {#integrity-registers}

The value of the Integrity Registers claim MUST conform to the `integrity-registers` rule below.
The JWT claim name is `integrity-registers` and the CWT claim key is TBD1 ({{iana-claims}}).
Each member of the map associates a register identifier with exactly one `digest` as defined in {{Section 4.2 of RFC10013}}.

~~~cddl
{::include-fold cddl/integrity-registers.cddl}
~~~

The `JC` generic from {{Appendix D of RFC9711}} selects the first type for JSON and the second for CBOR.
A numbered register uses an unsigned integer key in CBOR and its canonical decimal spelling in JSON, with no leading zero except for the single digit `0`.
A named register uses the same text key in both encodings and contains at least one character other than an ASCII decimal digit.
These rules preserve register identity across serializations.

The first element of the digest array identifies the hash algorithm by its integer ID or Hash Name String in the Named Information Hash Algorithm Registry, as specified in {{RFC10013}}.
The second element carries the digest bytes as a CBOR byte string or an unpadded base64url string in JSON.
The following examples report the same values for numbered register 7 and named register `boot`, both using SHA-256.

~~~cbor-diag
{::include-fold cddl/examples/integrity-registers.diag}
~~~

~~~json
{::include-fold cddl/examples/integrity-registers.json}
~~~

# Security Considerations {#security}

A compromised Attester can supply a RIM source under its control and publish Reference Values that match its compromised state.
Authenticating the EAT establishes who reported the register contents.
The Verifier needs a separate basis for trusting the party that supplied the appraisal material.
Before using a retrieved Endorsement or Reference Value for appraisal, the Verifier MUST independently establish its authenticity, its issuer's authority for the measured component, and its applicability to the event.
For example, a Verifier can validate a signed CoRIM under a trust anchor provisioned for the component supplier and check its validity period and target environment.

An Attester can also direct a consumer to a service reachable only from the consumer's network.
Consumers should apply local policy to the destination of each request, including redirects.
When relying on an event log, the Verifier needs to check that replay yields the corresponding register values in authenticated Evidence.

# Privacy Considerations {#privacy}

A RIM selector or manifest URI can disclose which firmware or hardware a device uses.
An embedded CoSERV query can also identify a particular Attester instance, allowing the service to correlate requests over time.
A query sent using GET can be retained in URI logs.
Profiles should use class or group selectors when instance-level selection is unnecessary, and consumers should protect requests in transit and limit retention of identifying query data.
The privacy considerations of {{I-D.ietf-rats-coserv}} and {{RFC9711}} apply.

# IANA Considerations {#iana}

## New CBOR Tags

{:aside}
> **RFC Editor:** This document uses the CPA (code point allocation) convention described in {{?I-D.bormann-cbor-draft-numbers}}.
> For each usage of the term "CPA", please remove the prefix "CPA" from the indicated value and replace the residue with the value assigned by IANA.
> Perform an analogous substitution for all other occurrences of the prefix "CPA" in the document.
> Finally, please remove this note.

IANA is requested to allocate the following values in the "CBOR Tags" registry established by {{RFC8949}}.

| Requested tag | Data item | Semantics | Reference |
| --- | --- | --- | --- |
| CPA88 | map | RIM source using CoSERV RIM identifiers | {{rim-sources}} of this document |
| CPA89 | map | RIM source using an embedded CoSERV query | {{rim-sources}} of this document |
| CPA90 | map | RIM source using a URI template | {{rim-sources}} of this document |
| CPA91 | map | RIM source using static URIs | {{rim-sources}} of this document |

{:aside}
> **RFC Editor:** Please update the CDDL and examples if IANA assigns different tag values.

## New EAT Claims {#iana-claims}

IANA is requested to register the Integrity Registers claim in the "CBOR Web Token (CWT) Claims" registry established by {{!RFC8392}} with the following parameters.

* Claim Name: integrity-registers
* Claim Description: Observed integrity register values and their hash algorithms
* JWT Claim Name: integrity-registers
* Claim Key: TBD1 (to be assigned by IANA)
* Claim Value Type(s): map
* Change Controller: IETF
* Specification Document(s): {{integrity-registers}} of this document

IANA is also requested to register the claim in the "JSON Web Token Claims" registry established by {{!RFC7519}} with the following parameters.

* Claim Name: integrity-registers
* Claim Description: Observed integrity register values and their hash algorithms
* Change Controller: IETF
* Specification Document(s): {{integrity-registers}} of this document

{:aside}
> **RFC Editor:** Please replace TBD1 throughout this document with the assigned CWT claim key and remove these instructions before publication.

--- back

# Acknowledgments
{:numbered="false"}
