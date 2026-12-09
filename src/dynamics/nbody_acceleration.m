function acceleration = nbody_acceleration(position, masses, gravity, options)
  if (nargin < 4), options = struct(); endif
  options = defaults(options, struct('method','direct','softening',0,'theta',0.5,'block_size',64));
  masses = masses(:);
  bodies = rows(position);
  acceleration = zeros(size(position));
  soft2 = options.softening^2;
  switch options.method
    case 'direct'
      for first = 1:bodies-1
        others = first+1:bodies;
        offsets = position(others,:) - position(first,:);
        distance2 = sum(offsets.^2,2) + soft2;
        if (any(distance2 == 0)), error('OrbitLab:Singularity', 'Coincident bodies'); endif
        pair = gravity * offsets ./ (distance2.*sqrt(distance2));
        acceleration(first,:) += masses(others).' * pair;
        acceleration(others,:) -= masses(first) * pair;
      endfor
    case {'vectorized','blocked'}
      block = bodies;
      if (strcmp(options.method,'blocked'))
        block = options.block_size;
        validateattributes(block, {'numeric'}, {'scalar','real','finite','integer','positive'});
      endif
      for start = 1:block:bodies
        indexes = start:min(start+block-1,bodies);
        dx = position(:,1).' - position(indexes,1);
        dy = position(:,2).' - position(indexes,2);
        dz = position(:,3).' - position(indexes,3);
        distance2 = dx.^2 + dy.^2 + dz.^2 + soft2;
        self = sub2ind(size(distance2), 1:numel(indexes), indexes);
        distance2(self) = Inf;
        if (any(distance2(:) == 0)), error('OrbitLab:Singularity', 'Coincident bodies'); endif
        factor = gravity * masses.' ./ (distance2.*sqrt(distance2));
        acceleration(indexes,:) = [sum(factor.*dx,2),sum(factor.*dy,2),sum(factor.*dz,2)];
      endfor
    case 'tree'
      validateattributes(options.theta, {'numeric'}, {'scalar','real','finite','nonnegative'});
      low = min(position,[],1);
      high = max(position,[],1);
      width = max(high-low);
      tree = build_tree(position, masses, 1:bodies, (low+high)/2, width, 0);
      for body = 1:bodies
        acceleration(body,:) = gravity * tree_force(tree, position, masses, body, soft2, options.theta, true);
      endfor
    otherwise
      error('OrbitLab:UnknownForceMethod', 'Unknown force method: %s', options.method);
  endswitch
endfunction

function node = build_tree(position, masses, indexes, center, width, depth)
  mass = sum(masses(indexes));
  centroid = center;
  if (mass > 0), centroid = masses(indexes).' * position(indexes,:) / mass; endif
  node = struct('indexes',indexes,'children',{{}},'center',center,'width',width, ...
                'centroid',centroid,'mass',mass);
  if (numel(indexes) <= 8 || mass == 0 || width == 0 || depth == 40), return; endif
  octants = 1 + (position(indexes,:) >= center) * [1;2;4];
  node.indexes = [];
  node.children = cell(1,8);
  for octant = unique(octants).'
    subset = indexes(octants == octant);
    offset = 2*double(bitget(uint8(octant-1), 1:3))-1;
    node.children{octant} = build_tree(position, masses, subset, center+offset*width/4, width/2, depth+1);
  endfor
endfunction

function force = tree_force(node, position, masses, body, soft2, theta, contains_target)
  force = [0,0,0];
  if (node.mass == 0), return; endif
  if (isempty(node.children))
    others = node.indexes(node.indexes != body & masses(node.indexes).' > 0);
    if (isempty(others)), return; endif
    offset = position(others,:) - position(body,:);
    distance2 = sum(offset.^2,2) + soft2;
    if (any(distance2 == 0)), error('OrbitLab:Singularity', 'Coincident bodies'); endif
    force = masses(others).' * (offset ./ (distance2.*sqrt(distance2)));
    return;
  endif
  offset = node.centroid - position(body,:);
  distance = norm(offset);
  if (! contains_target && node.width < theta*distance)
    force = node.mass * offset / (distance^2+soft2)^(3/2);
    return;
  endif
  target_octant = 1 + (position(body,:) >= node.center)*[1;2;4];
  for index = find(! cellfun(@isempty,node.children))
    force += tree_force(node.children{index}, position, masses, body, soft2, theta, ...
                        contains_target && target_octant == index);
  endfor
endfunction
