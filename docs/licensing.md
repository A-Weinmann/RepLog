# Licensing and rights concept

**Project lead's decision:** publicly viewable source code and voluntary collaboration, with official publication and potential funding exclusively by the project owner. No permission to use RepLog code in other apps or distribute modified copies as an independent app. No sales/donation model for third parties based on protected RepLog code. The official app should remain free; voluntary project support is a separate decision.

**Status:** source-available, not OSI open source. The following text is a working draft for legal review, not a license already granted. The current [rights notice](../LICENSE.md) remains in place. Before publication, clarify the actual rights holder (full identity), chain of rights and legally effective acceptance of terms. No publication has taken place. This English translation preserves the draft's intent; it is not an authoritative legal instrument.

## Which license is suitable?

| Model | Suitability |
|---|---|
| MIT / Apache-2.0 | No: reuse and redistribution including commercial use are permitted. |
| MPL-2.0 / GPL-3.0 | No: disclosure obligations apply, but others may distribute derived apps, including for payment. |
| PolyForm Noncommercial 1.0.0 | No: permits noncommercial redistribution and modifications. |
| PolyForm Strict 1.0.0 | Close to distribution prohibition, but does not permit modifications as a general license. Separate modification permission needed; it also permits other noncommercial uses. |
| Custom narrowly limited source-available/contribution license | Recommended for review: expressly limited to inspection, local development and submitting contributions; no independent distribution or general code reuse. |

An actual open-source license cannot generally exclude commercial use. GitHub Terms of Service D.5 allow viewing and forking a public repository **within GitHub**, even without an additional license. No license text should misrepresent this. A fork for contributing is not the same as permission for app-store distribution. Public copies can persist afterwards.

## Draft: narrowly limited project license

**Not yet effective — replace placeholders before signing: [full name/address of rights holder], [approval date], https://github.com/A-Weinmann/RepLog.**

1. **Scope:** Only project-specific components of RepLog that the licensor actually has authority to license (source code, original documentation, original protectable graphics). Third-party components and rights already granted are unaffected.
2. **Permission:** A nonexclusive right to inspect the source code, reproduce it locally, build and modify it for one's own non-distributed learning, development and testing purposes in connection with the official RepLog project, and submit improvements to the official project through issues and pull requests. Publication of contributions/forks within GitHub only to the extent allowed by platform terms or these collaboration purposes. No additional general license grant to third parties.
3. **Not permitted without written consent:** Incorporating protected RepLog code or derived works into other products, publishing as a separate app, distributing externally, offering in a store under another name, providing as one's own download/hosted service, commercially exploiting, sublicensing, or using project brand/logo to imply official publication. No prohibition on independently authored solutions to the same idea, public-domain parts or statutorily mandatory use.
4. **Official builds:** App binaries officially released by the rights holder may be installed free of charge and used for their intended purpose under separate end-user terms. Permission to use a build does not grant general source-code or distribution rights. Observe statutory backup, exhaustion and other rights.
5. **Contributions:** Before accepting a PR, the project owner must have sufficient usage rights (see draft below). Project lead decides on merges, package ID, brand, releases, publication, funding model and grants of additional usage rights. No guarantee that contributions will be accepted or published.
6. **Notices:** Preserve existing copyright, license and third-party notices. Do not make claims about rights in purely AI-generated or otherwise unprotectable material without review. No entitlement to support, updates or specific features; liability, termination, choice of law and consumer rights to be supplemented after legal review. Mandatory law and GitHub's platform terms prevail.

## Draft: Contributor License Agreement (CLA)

Before merging, obtain demonstrable, voluntary acceptance by the specific contributor (GitHub account plus required identification). A checkbox or PR alone without explicit terms, version and evidence is insufficient as a blanket record.

- Contribution identification: specifically identified pull request, commit SHAs and associated content. Contributor is authorized to grant the rights (or relevant rights holder, e.g. employer, consents).
- Copyright remains with its author. Intended grant: worldwide, for the duration of applicable protection, **exclusive** usage rights to the actual RepLog rights holder to incorporate and exploit the specific contribution as part of RepLog and derived RepLog versions, including reproduction, adaptation, making available publicly, distribution, commercial and noncommercial publication and purpose-appropriate sublicensing. Scope and exceptions require legal review; no claim to general skills or independent original works.
- Contributor may additionally opt to be credited as author; moral rights remain unaffected. No transfer of rights in pre-existing third-party libraries. Document third-party content with source, version, license and modifications.
- Collaboration is voluntary; compensation, participation or acceptance is not promised. Mandatory statutory claims, any effective individual agreements and third-party rights are not excluded.
- Record license/CLA version, identity, date, documented consent and associated commits in a traceable, data-minimizing manner. No sensitive personal contractual information in public Git. No merging external contributions without separate written approval until final agreement.
- Existing contributions, AI-assisted content, employment relationship and images/designs must be separately reviewed for original protectability and chain of rights. Maintainer can only grant rights actually held. A general DCO (Developer Certificate of Origin) alone does not substitute for this specific grant of exploitation rights.

## Third parties and assets

- Manrope: SIL Open Font License 1.1, original notice in [OFL.txt](../app/assets/fonts/OFL.txt). Do not subject it to RepLog project license; include original license text in app binary.
- Flutter/Dart, Dart packages, native plugins, Android/iOS libraries, Node/SQLite and container base: their original rights/license texts remain authoritative; review full inventory from final dependency tree and native builds before publication. Flutter license screen contains package license texts; it does not replace full asset/native audit.
- Original generated muscle/equipment imagery and RepLog brand: document creation process, services used, inputs, terms of use and any human creative contributions. No guarantee of exclusive rights in AI-generated material. Review old web assets in archive separately.
- Consider protecting project name/app logo after trademark research; trademark rights do not replace source-code rights. Do not promise contractual claims over mere ideas.

## Practical rights review and acceptance workflow

- Scope the proposed grant to project-owned work in this repository only. The definitive agreement must identify the actual licensor, terms version, acceptance method, and rights-cleared content; keep records privately and do not expose personal addresses in public Git simply for convenience.
- Maintain a private proof-of-rights inventory for each source contribution and original asset (including the pre-existing 16 anatomy PNGs and 12 equipment PNGs, font provenance, generation prompts/service terms, source inputs and human modifications). The current visual assets are not independently validated for anatomical accuracy or exclusive rights.
- Before accepting external PRs, obtain the approved versioned contributor agreement and record its acceptance, authorized contributor identity, scope/commit IDs and rights provenance separately. For any third-party code or library, retain applicable notices and comply with its license. A PR template checkbox is a review reminder, not a binding CLA.
- A final public source-available license and CLA need legal review. Do not activate the draft automatically when changing repository visibility. Official binary end-user terms, store operator/privacy notices, funding decisions and brand clearance are separate.

## Before public publication

- [ ] Clarify rights holder's identity and existing rights for every part of the current source snapshot and any material derived from earlier private development.
- [ ] Legal advice: finalize source-available license and CLA (German/EU law, platform terms, liability, consumer protection, mandatory exceptions); official app EULA, free-use and donation rules separately.
- [ ] Place finalized license at root; retain original third-party notices; document contribution acceptance and protect review rules.
- [ ] Put store publisher and signing under exclusive maintainer control; brand/name review. Publication remains a separate decision.

## Legal framework references

- [OSI: Open source and commercial use](https://opensource.org/faq)
- [GitHub Terms of Service, D.5–6](https://docs.github.com/en/site-policy/github-terms/github-terms-of-service)
- [GitHub: Licensing a repository](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository)
- [PolyForm Strict](https://polyformproject.org/licenses/strict/1.0.0), [NonCommercial](https://polyformproject.org/licenses/noncommercial/1.0.0)
- [UrhG §29](https://www.gesetze-im-internet.de/urhg/__29.html), [§31](https://www.gesetze-im-internet.de/urhg/__31.html), [§69a](https://www.gesetze-im-internet.de/urhg/__69a.html), [§69c](https://www.gesetze-im-internet.de/urhg/__69c.html), [§69d](https://www.gesetze-im-internet.de/urhg/__69d.html), [§69b](https://www.gesetze-im-internet.de/urhg/__69b.html)
