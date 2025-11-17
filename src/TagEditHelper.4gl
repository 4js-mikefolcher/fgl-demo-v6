# All these functions were pulled directly from the documentation

PUBLIC FUNCTION fill_proposals(
    dlg ui.Dialog,
    curr_tags STRING,
    reftags DYNAMIC ARRAY OF STRING
) RETURNS INTEGER
    DEFINE proptags DYNAMIC ARRAY OF STRING
    IF taglist_to_proposals(curr_tags, reftags, proptags) < 0 THEN
        RETURN -1
    END IF
    CALL dlg.setCompleterItems(proptags)
    RETURN 0
END FUNCTION

PUBLIC FUNCTION taglist_to_proposals(
    field_value STRING,
    refs DYNAMIC ARRAY OF STRING,
    prop DYNAMIC ARRAY OF STRING
) RETURNS INTEGER
    DEFINE x, lx, n INTEGER
    DEFINE tok base.StringTokenizer
    DEFINE element STRING
    DEFINE elements DYNAMIC ARRAY OF STRING
    DEFINE candidates DYNAMIC ARRAY OF STRING
    DEFINE current_value STRING

    CALL prop.clear()

    IF length(field_value) == 0 THEN
        RETURN 0
    END IF

    -- The element to check is always the last item in the multi-value string
    --
    --    Support;Sales;      <-- "Sales" (complete element)
    --    Support;Sa          <-- "Sa"    (partial or new element)
    --
    -- If ON CHANGE completion is triggered, it's because the user is editing
    -- this last element or has validated the selection of a new element in
    -- proposals.

    -- First, split current field value in to individual elements
    LET tok = base.StringTokenizer.create(field_value, ";")
    LET x = 0
    WHILE tok.hasMoreTokens()
        LET element = tok.nextToken()
        IF element IS NOT NULL THEN
            LET elements[x := x + 1] = element
            LET lx = x
        END IF
    END WHILE

    -- Save the last element to check, and remove it from the elements array, as
    -- it will be used later to check if already used
    LET element = elements[lx]
    CALL elements.deleteElement(lx)
    FOR x = 1 TO elements.getLength()
        LET current_value = current_value, (elements[x] || ";")
    END FOR

    -- Ending separator means last element is complete / selected from proposals
    -- by the end user, so we just append it to the reference list, if is not
    -- yet in that list.
    IF field_value.getCharAt(field_value.getLength()) == ";" THEN
        -- Check for duplicated usage
        IF array_search_ignore_case(elements, element) > 0 THEN
            RETURN -1
        END IF
        -- Here you can add some business rules if you want to deny this new
        -- element creation...
        IF array_search_ignore_case(refs, element) == 0 THEN
            LET refs[refs.getLength() + 1] = element
        END IF
        -- In any case, ending sep means no proposals are required
        RETURN 0
    END IF

    -- Now search in the reference list if last element exists, or looks like
    -- and fill the candidates list
    LET x = 0
    FOR n = 1 TO refs.getLength()
        IF refs[n].toUpperCase() MATCHES (element.toUpperCase() || "*") THEN
            IF array_search_ignore_case(elements, refs[n]) == 0 THEN
                LET candidates[x := x + 1] = refs[n]
            END IF
        END IF
    END FOR

    -- Fill the proposals with existing elements, one element candidates
    FOR x = 1 TO candidates.getLength()
        LET prop[prop.getLength() + 1] = current_value, (candidates[x] || ";")
    END FOR

    RETURN 0

END FUNCTION

PUBLIC FUNCTION array_search_ignore_case(
    arr DYNAMIC ARRAY OF STRING,
    element STRING
) RETURNS INTEGER
    DEFINE x INTEGER
    FOR x = 1 TO arr.getLength()
        IF arr[x].toUpperCase() == element.toUpperCase() THEN
            RETURN x
        END IF
    END FOR
    RETURN 0
END FUNCTION