;; spiral-core-exchange

;; System response code definitions for operational feedback
(define-constant RESPONSE-MISSING-RECORD (err u404))
(define-constant RESPONSE-INVALID-IDENTIFIER (err u410))
(define-constant RESPONSE-INVALID-LOCATION (err u411))
(define-constant RESPONSE-INVALID-DESCRIPTION (err u412))
(define-constant RESPONSE-INVALID-MISSION (err u413))
(define-constant RESPONSE-NO-DATA-PROVIDED (err u414))
(define-constant RESPONSE-RECORD-EXISTS (err u409))

;; Primary storage mechanisms for protocol participants and activities

;; Professional contributor registry with competency tracking
(define-map contributor-registry
    principal
    {
        display-name: (string-ascii 100),
        skill-categories: (list 10 (string-ascii 50)),
        geographic-zone: (string-ascii 100),
        profile-summary: (string-ascii 500)
    }
)

;; Organization registry for institutional participants
(define-map organization-registry
    principal
    {
        organization-name: (string-ascii 100),
        industry-focus: (string-ascii 50),
        geographic-zone: (string-ascii 100)
    }
)

;; Mission posting registry for collaborative initiatives
(define-map mission-registry
    principal
    {
        mission-title: (string-ascii 100),
        mission-description: (string-ascii 500),
        mission-creator: principal,
        geographic-zone: (string-ascii 100),
        required-skills: (list 10 (string-ascii 50))
    }
)

;; Data retrieval functions for protocol information access

;; Fetch mission details from registry storage
(define-read-only (get-mission-information (mission-key principal))
    (match (map-get? mission-registry mission-key)
        mission-data (ok mission-data)
        RESPONSE-MISSING-RECORD
    )
)

;; Contributor management functions for professional profile operations

;; Register new contributor in the protocol network
(define-public (register-new-contributor
    (display-name (string-ascii 100))
    (skill-categories (list 10 (string-ascii 50)))
    (geographic-zone (string-ascii 100))
    (profile-summary (string-ascii 500)))
    (let
        (
            (caller-address tx-sender)
            (current-registration (map-get? contributor-registry caller-address))
        )
        (if (is-none current-registration)
            (begin
                (if (or (is-eq display-name "")
                        (is-eq geographic-zone "")
                        (is-eq (len skill-categories) u0)
                        (is-eq profile-summary ""))
                    (err RESPONSE-INVALID-DESCRIPTION)
                    (begin
                        (map-set contributor-registry caller-address
                            {
                                display-name: display-name,
                                skill-categories: skill-categories,
                                geographic-zone: geographic-zone,
                                profile-summary: profile-summary
                            }
                        )
                        (ok "Contributor registration completed successfully.")
                    )
                )
            )
            (err RESPONSE-RECORD-EXISTS)
        )
    )
)

;; Update contributor profile information
(define-public (update-contributor-profile
    (display-name (string-ascii 100))
    (skill-categories (list 10 (string-ascii 50)))
    (geographic-zone (string-ascii 100))
    (profile-summary (string-ascii 500)))
    (let
        (
            (caller-address tx-sender)
            (current-registration (map-get? contributor-registry caller-address))
        )
        (if (is-some current-registration)
            (begin
                (if (or (is-eq display-name "")
                        (is-eq geographic-zone "")
                        (is-eq (len skill-categories) u0)
                        (is-eq profile-summary ""))
                    (err RESPONSE-INVALID-DESCRIPTION)
                    (begin
                        (map-set contributor-registry caller-address
                            {
                                display-name: display-name,
                                skill-categories: skill-categories,
                                geographic-zone: geographic-zone,
                                profile-summary: profile-summary
                            }
                        )
                        (ok "Contributor profile updated successfully.")
                    )
                )
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Remove contributor from protocol registry
(define-public (remove-contributor-registration)
    (let
        (
            (caller-address tx-sender)
            (current-registration (map-get? contributor-registry caller-address))
        )
        (if (is-some current-registration)
            (begin
                (map-delete contributor-registry caller-address)
                (ok "Contributor registration removed successfully.")
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Organization management functions for institutional profile operations

;; Register new organization in protocol network
(define-public (register-new-organization
    (organization-name (string-ascii 100))
    (industry-focus (string-ascii 50))
    (geographic-zone (string-ascii 100)))
    (let
        (
            (caller-address tx-sender)
            (current-registration (map-get? organization-registry caller-address))
        )
        (if (is-none current-registration)
            (begin
                (if (or (is-eq organization-name "")
                        (is-eq industry-focus "")
                        (is-eq geographic-zone ""))
                    (err RESPONSE-INVALID-LOCATION)
                    (begin
                        (map-set organization-registry caller-address
                            {
                                organization-name: organization-name,
                                industry-focus: industry-focus,
                                geographic-zone: geographic-zone
                            }
                        )
                        (ok "Organization registration completed successfully.")
                    )
                )
            )
            (err RESPONSE-RECORD-EXISTS)
        )
    )
)

;; Update organization profile information
(define-public (update-organization-profile
    (organization-name (string-ascii 100))
    (industry-focus (string-ascii 50))
    (geographic-zone (string-ascii 100)))
    (let
        (
            (caller-address tx-sender)
            (current-registration (map-get? organization-registry caller-address))
        )
        (if (is-some current-registration)
            (begin
                (if (or (is-eq organization-name "")
                        (is-eq industry-focus "")
                        (is-eq geographic-zone ""))
                    (err RESPONSE-INVALID-LOCATION)
                    (begin
                        (map-set organization-registry caller-address
                            {
                                organization-name: organization-name,
                                industry-focus: industry-focus,
                                geographic-zone: geographic-zone
                            }
                        )
                        (ok "Organization profile updated successfully.")
                    )
                )
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Remove organization from protocol registry
(define-public (remove-organization-registration)
    (let
        (
            (caller-address tx-sender)
            (current-registration (map-get? organization-registry caller-address))
        )
        (if (is-some current-registration)
            (begin
                (map-delete organization-registry caller-address)
                (ok "Organization registration removed successfully.")
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Mission management functions for collaborative initiative operations

;; Create new mission posting in protocol network
(define-public (create-mission-posting
    (mission-title (string-ascii 100))
    (mission-description (string-ascii 500))
    (geographic-zone (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-address tx-sender)
            (current-mission (map-get? mission-registry caller-address))
        )
        (if (is-none current-mission)
            (begin
                (if (or (is-eq mission-title "")
                        (is-eq mission-description "")
                        (is-eq geographic-zone "")
                        (is-eq (len required-skills) u0))
                    (err RESPONSE-INVALID-MISSION)
                    (begin
                        (map-set mission-registry caller-address
                            {
                                mission-title: mission-title,
                                mission-description: mission-description,
                                mission-creator: caller-address,
                                geographic-zone: geographic-zone,
                                required-skills: required-skills
                            }
                        )
                        (ok "Mission posting created successfully.")
                    )
                )
            )
            (err RESPONSE-RECORD-EXISTS)
        )
    )
)

;; Update existing mission posting information
(define-public (update-mission-posting
    (mission-title (string-ascii 100))
    (mission-description (string-ascii 500))
    (geographic-zone (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-address tx-sender)
            (current-mission (map-get? mission-registry caller-address))
        )
        (if (is-some current-mission)
            (begin
                (if (or (is-eq mission-title "")
                        (is-eq mission-description "")
                        (is-eq geographic-zone "")
                        (is-eq (len required-skills) u0))
                    (err RESPONSE-INVALID-MISSION)
                    (begin
                        (map-set mission-registry caller-address
                            {
                                mission-title: mission-title,
                                mission-description: mission-description,
                                mission-creator: caller-address,
                                geographic-zone: geographic-zone,
                                required-skills: required-skills
                            }
                        )
                        (ok "Mission posting updated successfully.")
                    )
                )
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

;; Remove mission posting from protocol registry
(define-public (remove-mission-posting)
    (let
        (
            (caller-address tx-sender)
            (current-mission (map-get? mission-registry caller-address))
        )
        (if (is-some current-mission)
            (begin
                (map-delete mission-registry caller-address)
                (ok "Mission posting removed successfully.")
            )
            (err RESPONSE-MISSING-RECORD)
        )
    )
)

